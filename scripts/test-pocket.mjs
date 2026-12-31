import assert from 'node:assert/strict';
import { readdirSync, readFileSync, existsSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';
import { runInNewContext } from 'node:vm';

const root = new URL('../entry/src/main/',import.meta.url);
const load = name => readFileSync(new URL(name,root),'utf8');
const pkg='ets/gamesNext/pocket/';
const files=['ets/shell/AchievementModule.ets','ets/shell/GameModule.ets','ets/shell/GameRegistry.ets',
  'ets/shell/AchievementRegistry.ets','ets/shell/AchievementEngine.ets',pkg+'Play.ets',
  ...readdirSync(new URL(pkg+'rules',root)).filter(n=>n.endsWith('.ets')).map(n=>pkg+'rules/'+n),pkg+'Factory.ets'];
const text=files.map(load).join('\n').replace(/^import [\s\S]*?;\s*$/gm,'').replace(/^export /gm,'');
const api=runInNewContext(stripTypeScriptTypes(text)+'\n({createPlay,POCKET_MODULES,gameLogoPath,emptyAchievementState,applyAchievementEvent,achievementRegistryIssues,GAME_MODULES})');
const plain=o=>JSON.parse(JSON.stringify(o));
const start=(id,level=1,seed=3214)=>{const g=api.createPlay(id);g.reset(level,seed);return g};
const registered=api.POCKET_MODULES;
assert.equal(api.achievementRegistryIssues().length,0);
assert.equal(registered.length,new Set(registered.map(g=>g.id)).size);
assert.equal(registered.length,new Set(registered.map(g=>g.title)).size);
const available = file => existsSync(new URL('resources/rawfile/'+file,root));
let checks=0;
for(const m of registered){
  const id=m.id;
  assert(available(api.gameLogoPath(id)),id+' missing art');
  assert(available('app/achievements/ach_'+id.toLowerCase()+'.svg'));
  const award=api.applyAchievementEvent(api.emptyAchievementState(),{
    eventId:id+'-1',sessionId:id+'-run',gameId:id,type:'sessionEnd',occurredAt:123456,
    isOfficial:true,facts:[{key:'won',value:1},{key:'score',value:100}]});
  assert(award.state.progresses.some(p=>p.achievementId===id+'.first' && p.unlockedAt>0),id+' award');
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
        assert(!copy.restore('{"format":1}'));
      }
      checks++;
    }
    assert(changed,id+' responds to input');
    g.reset(seed,seed*70429);assert.equal(g.serialize(),initial,id+' reproducible reset');
  }
  const {exercise}=await import('./pocket/'+id+'.mjs');
  await exercise((level=1,seed=3214)=>start(id,level,seed),assert,plain);
  console.log('PASS '+m.title);
}
console.log('PASS '+registered.length+' unique game routes, '+checks+' inputs, save/restore, artwork, awards');
