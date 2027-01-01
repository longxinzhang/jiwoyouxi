import assert from 'node:assert/strict';
import { readdirSync, readFileSync, existsSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';
import { runInNewContext } from 'node:vm';

const root = new URL('../entry/src/main/',import.meta.url);
const load = name => readFileSync(new URL(name,root),'utf8');
const pkg='ets/gamesNext/pocket/';
const files=['ets/shell/AchievementModule.ets','ets/shell/GameModule.ets','ets/shell/GameRegistry.ets',
  'ets/shell/AchievementRegistry.ets','ets/shell/AchievementEngine.ets',pkg+'Play.ets',pkg+'Goals.ets',
  ...readdirSync(new URL(pkg+'rules',root)).filter(n=>n.endsWith('.ets')).map(n=>pkg+'rules/'+n),pkg+'Factory.ets'];
const text=files.map(load).join('\n').replace(/^import [\s\S]*?;\s*$/gm,'').replace(/^export /gm,'');
const api=runInNewContext(stripTypeScriptTypes(text)+'\n({createPlay,POCKET_MODULES,STUDIO_MODULES,gameLogoPath,emptyAchievementState,applyAchievementEvent,achievementRegistryIssues,GAME_MODULES,resultEvent,achievementGroupsForState,achievementSummaryForState,normalizeAchievementState,ACHIEVEMENT_DEFINITIONS})');
const plain=o=>JSON.parse(JSON.stringify(o));
const start=(id,level=1,seed=3214)=>{const g=api.createPlay(id);g.reset(level,seed);return g};
const registered=api.POCKET_MODULES;
assert.equal(api.achievementRegistryIssues().length,0);
assert.equal(registered.length,new Set(registered.map(g=>g.id)).size);
assert.equal(registered.length,new Set(registered.map(g=>g.title)).size);
const available = file => existsSync(new URL('resources/rawfile/'+file,root));
let checks=0;
const badgeFiles=new Set();
const tier=(state,id,suffix)=>state.progresses.find(p=>p.achievementId===id+'.'+suffix);
const intro=api.achievementSummaryForState(api.emptyAchievementState());
assert.equal(intro.total,37+(registered.length+api.STUDIO_MODULES.length)*3);

for(const m of [...registered,...api.STUDIO_MODULES]){
  const id=m.id;
  assert(available(api.gameLogoPath(id)),id+' missing art');
  assert(available('app/achievements/ach_'+id.toLowerCase()+'.svg'));
  const award=api.applyAchievementEvent(api.emptyAchievementState(),{
    eventId:id+'-1',sessionId:id+'-run',gameId:id,type:'sessionEnd',occurredAt:123456,
    isOfficial:true,facts:[{key:'won',value:1},{key:'score',value:100}]});
  assert(award.state.progresses.some(p=>p.achievementId===id+'.first' && p.unlockedAt>0),id+' award');
  const medals=api.ACHIEVEMENT_DEFINITIONS.filter(d=>d.gameId===id);
  assert.equal(medals.length,3);
  for(const d of medals){
    assert(available(d.badgeAssetPath)&&!badgeFiles.has(d.badgeAssetPath),d.id);
    badgeFiles.add(d.badgeAssetPath);
  }
  const old=api.normalizeAchievementState({...api.emptyAchievementState(),progresses:[tier(award.state,id,'first')]});
  assert.equal(tier(old,id,'trio').current,1);
  const session=(key,won,mastered)=>({eventId:id+'-event-'+key,sessionId:id+'-session-'+key,
    gameId:id,type:'sessionEnd',occurredAt:10000+key,isOfficial:true,
    facts:[{key:'won',value:won},{key:'mastered',value:mastered}]});
  const noWin=api.applyAchievementEvent(api.emptyAchievementState(),session(0,0,1));
  assert(!noWin.state.progresses.some(p=>p.achievementId.startsWith(id+'.')));
  const twice=api.applyAchievementEvent(old,session(1,1,0));
  assert.equal(tier(twice.state,id,'trio').current,2);
  assert(!tier(twice.state,id,'master'));
  const again=api.applyAchievementEvent(twice.state,{...session(1,1,0),eventId:'new-event-id'});
  assert.equal(tier(again.state,id,'trio').current,2);
  const third=api.applyAchievementEvent(again.state,session(2,1,1));
  assert(tier(third.state,id,'trio').unlockedAt>0&&tier(third.state,id,'master').unlockedAt>0);
  assert.equal(api.applyAchievementEvent(third.state,session(2,1,1)).newlyUnlocked.length,0);
  const group=api.achievementGroupsForState(third.state,'unlocked').find(g=>g.definition.gameId===id);
  assert.equal(group.items.length,3,id);
  if(api.STUDIO_MODULES.includes(m))continue;
  for(let seed=1;seed<=8;seed++){
    const g=start(id,seed,seed*70429);
    assert.equal(g.id,id);
    const initial=g.serialize();
    let changed=false;
    for(let k=0;k<64;k++){
      const v=g.view();
      assert(v.pieces.length && v.pieces.length<260,id+' render');
      assert(v.status && v.keys.length<=6);
      for(const p of v.pieces){
        assert([p.x,p.y,p.w,p.h,p.font].every(Number.isFinite)&&p.w>0&&p.h>0,id+' geometry '+JSON.stringify(p));
        if(p.image && k<3)assert(available('gamesNext/'+(p.image.startsWith('+')?'pocket/art/'+p.image.slice(1):'oddYard/art/'+p.image)+'.svg'),p.image);
      }
      if(g.s.end)break;
      const cells=v.pieces.filter(p=>p.action>=0);
      if(g.gesture)g.drag(25+((k*43)%320),30+((k*23)%300),k%3===0);
      if(v.keys.length && (k%2===0||!cells.length))g.press(-1-((k+seed)%v.keys.length));
      else if(cells.length)g.press(cells[(k*7+seed)%cells.length].action);
      if(g.playing())g.tick(.04);
      if(g.serialize()!==initial)changed=true;
      if(k%17===0){
        const copy=start(id);
        assert(copy.restore(g.serialize()),id+' restore');
        assert.equal(copy.serialize(),g.serialize(),id);
        assert.deepEqual(plain(copy.view().pieces),plain(g.view().pieces));
        if(!g.s.end&&g.view().undo) {
          const prior=copy.s.undos;
          assert(copy.undo(),id+' restored Undo');
          assert.equal(copy.s.undos,prior+1);
        }
        assert(!copy.restore('{"format":1}'));
      }
      checks++;
    }
    assert(changed,id+' responds to input');
    g.reset(seed,seed*70429);assert.equal(g.serialize(),initial,id+' reproducible reset');
  }
  if(registered.indexOf(m)>=30){
    assert(load(pkg+'rules/'+id[0].toUpperCase()+id.slice(1)+'.ets').includes('mastered()'),id+' mastery rule');
  }else assert(load(pkg+'Goals.ets').includes("case '"+id+"'"),id+' mastery rule');
  const {exercise}=await import('./pocket/'+id+'.mjs');
  await exercise((level=1,seed=3214)=>start(id,level,seed),assert,plain);
  console.log('PASS '+m.title);
}
const testGame=start('miniSudoku');
testGame.s.pendingAt=1780999989999;
testGame.s.end=1;testGame.s.steps=testGame.s.deck.filter(v=>!v).length;
const first=api.resultEvent(testGame);
const resumed=start('miniSudoku');assert(resumed.restore(testGame.serialize()));
assert.deepEqual(plain(api.resultEvent(resumed)),plain(first));
assert.equal(first.facts.find(f=>f.key==='mastered').value,1);
resumed.s.undos++;assert.equal(api.resultEvent(resumed).facts.find(f=>f.key==='mastered').value,0);
console.log('PASS '+badgeFiles.size+' personal medals, '+intro.total+' total, migration and duplicate handling');
console.log('PASS '+registered.length+' unique game routes, '+checks+' inputs, save/restore, artwork, awards');
