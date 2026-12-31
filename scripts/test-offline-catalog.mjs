// Verify the production hub selectors and every playable route against the actual registry.
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';
import vm from 'node:vm';
const root = new URL('../entry/src/main/', import.meta.url);
const ets = name => readFileSync(new URL('ets/'+name+'.ets',root),'utf8');
const hub = ets('pages/HubPage');
const index = ets('pages/Index');
const functions = ['category','categories','filtered','homeModules','gridWidth','gridColumns','favoriteModules','recentGames'];
const selectors = functions.map(name=>{
  const offset = hub.indexOf('  private '+name+'(');
  assert(offset>=0,name);
  return hub.slice(offset,hub.indexOf('\n  }',offset)+4);
});
let source = ['shell/AchievementModule','shell/GameModule','shell/GameRegistry','design/HubLayout'].map(ets).join('\n');
source += '\n'+hub.slice(hub.indexOf('const HOME_GAME_ORDER'),hub.indexOf('@Component'));
source += '\nclass Hub {\n'+selectors.join('\n')+'\n}';
source = source.replace(/^import [\s\S]*?;\s*$/gm,'').replace(/^export /gm,'');
const {Hub,gameLogoPath,hubLayout,isPocketGame}=vm.runInNewContext(stripTypeScriptTypes(source)+
  '\n({ Hub, gameLogoPath,hubLayout,isPocketGame })');
const page = new Hub();
page.session={gameFilter:'全部'};
const games=page.homeModules();
assert.equal(games.length,41);
assert.equal(new Set(games.map(g=>g.id)).size,41);
assert.equal(new Set(games.map(g=>g.title)).size,41);
assert.equal(games[10].id,'oddYard');
assert.equal(games.filter(g=>isPocketGame(g.id)).length,30);
assert.equal(new Set(games.map(g=>gameLogoPath(g.id))).size,41);
const archive = new Set();
for (const g of games) {
  assert(existsSync(new URL('resources/rawfile/'+gameLogoPath(g.id),root)),g.id);
  if(isPocketGame(g.id)) {
    assert(index.includes('isPocketGame(this.activeGame)'));
    assert(ets('gamesNext/pocket/Factory').includes("case '"+g.id+"'"));
  } else assert(index.includes("this.activeGame === '"+g.id+"'"),g.id);
  page.snapshot={favorites:[g.id],recent:[g.id]};
  assert.equal(page.favoriteModules()[0].id,g.id);
  assert.equal(page.recentGames()[0].id,g.id);
}
const counts=[];
for(const filter of page.categories()){
  page.session.gameFilter=filter;
  const arr=page.filtered();counts.push(arr.length);
  if(filter!=='全部') arr.forEach(g=>{assert(!archive.has(g.id));archive.add(g.id)});
  for(const width of [280,320,344,360,375,390,428,520,640,708,790,1010,1194,1280,1440,1920]){
    for(const scale of [1,1.25,1.6,2]){
      page.layout=hubLayout(width,820,undefined,[],scale);
      const n=page.gridColumns(false);
      const total=n*page.gridWidth(false)+(n-1)*page.layout.gap;
      assert(Math.abs(total-page.layout.contentWidth)<.001);
      if(arr.length===6)assert.equal(6%n,0,'six games use balanced rows');
    }
  }
}
assert.equal(archive.size,41);assert.deepEqual(counts,[41,11,6,6,6,6,6]);
for(const path of ['gamesNext/pocket','gamesNext/oddYard']){
  const folder=new URL('resources/rawfile/'+path+'/',root);
  for(const file of readdirSync(folder,{recursive:true,withFileTypes:true})){
    if(file.isFile())assert(/\.(svg|wav)$/.test(file.name), file.name);
  }
}
console.log('PASS 41 public routes, unique titles and logos, 7 filters, favorites, recents and 448 layout combinations.');
