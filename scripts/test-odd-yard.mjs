import assert from 'node:assert/strict';
import {readFileSync,existsSync} from 'node:fs';
import {stripTypeScriptTypes} from 'node:module';
import vm from 'node:vm';

const base = new URL('../entry/src/main/',import.meta.url);
const files = ['game/Cases','game/Puzzles','game/YardGame','ui/YardLayout','platform/YardWindow','platform/YardStorage'];
const code = files.map(f=>readFileSync(new URL('ets/gamesNext/oddYard/'+f+'.ets',base),'utf8')).join('\n')
  .replace(/^import .*;$/gm,'').replace(/^export /gm,'');
const windowHandlers = new Map(),displayHandlers = new Map();
const zero = {topRect:{height:0},bottomRect:{height:0},leftRect:{width:0},rightRect:{width:0}};
let rotations=[], bars=[], status=3, density=2, visible=false, saved='', error=false;
const host = {
  on:(k,v)=>windowHandlers.set(k,v),off:k=>windowHandlers.delete(k),
  getWindowProperties:()=>({windowRect:{left:100,top:90}}),
  getWindowAvoidArea:t=>t===1 ? {...zero,topRect:{height:60}} : {...zero,bottomRect:{height:44}},
  getPreferredOrientation:()=>11, setPreferredOrientation:async value=>rotations.push(value),
  getWindowSystemBarProperties:()=>({statusBarContentColor:'#original'}),
  setWindowSystemBarProperties:async v=>bars.push(v.statusBarContentColor)
};
const window = {getLastWindow:async()=>host,Orientation:{UNSPECIFIED:0,AUTO_ROTATION:1},
  WindowEventType:{WINDOW_HIDDEN:0,WINDOW_INACTIVE:1,WINDOW_SHOWN:2},
  AvoidAreaType:{TYPE_SYSTEM:1,TYPE_NAVIGATION_INDICATOR:2,TYPE_CUTOUT:3}};
const display = {on:(k,v)=>displayHandlers.set(k,v),off:k=>displayHandlers.delete(k),
  getFoldStatus:()=>status,isFoldable:()=>true,
  getCurrentFoldCreaseRegion:()=>({creaseRects:[{left:900,top:90,width:26,height:1600},{left:1750,top:90,width:30,height:1600}]})};
const store = {get:async()=>saved,put:async(k,v)=>{if(error)throw Error('busy');saved=v;},flush:async()=>{}};
const preferences = {getPreferences:async()=>store};
const api = vm.runInNewContext(stripTypeScriptTypes(code)+
  '\n({CASES,YardGame,makePuzzle,YardStorage,isProbe,isMemory,litAt,arrange,orientBands,yardPanes,yardUsesCreases,YardWindow})',
  {console:{warn(){}},window,display,preferences});
const {CASES,YardGame,makePuzzle,isProbe,isMemory,litAt,arrange} = api;
const clone=s=>JSON.parse(JSON.stringify(s));
let passed=0;
async function test(name, run){await run(); console.log('PASS', ++passed, name);}
function setup(stage,seed=42) {
  const g = new YardGame(), s=JSON.parse(g.serialize());
  s.stage=stage;s.seed=seed;s.stamps.fill(1,0,stage);
  assert(g.restore(JSON.stringify(s)));
  return g;
}
function restored(g){
  const copy=new YardGame();
  assert(copy.restore(g.serialize()));
  assert.equal(copy.serialize(),g.serialize());
  return copy;
}
function observe(g){
  const id=CASES[g.view().stage].id;
  if (g.view().tool) g.tool();
  if(id==='chorus'){g.tool();g.tool();}
  if(id==='home')g.tool();
  while(g.view().preview)g.tick();
}
function solve(g,byHint=false){
  const level=g.view().stage, id=CASES[level].id;
  const data=makePuzzle(level, JSON.parse(g.serialize()).seed);
  const answer=clone(data.answer);
  if(id==='reverse')answer.reverse();
  observe(g);
  for(const [k,i] of answer.entries()){
    if(byHint){g.hint();g.hint();assert.equal(g.view().focus,i);}
    if(isProbe(id)){
      g.tap(i);assert(!g.view().won);
    }
    g.tap(i);
    assert.equal(g.view().won,k===answer.length-1,id+' step '+k);
    restored(g);
  }
  assert(g.view().won);assert.equal(g.view().stamps[level],byHint?1:2);
}
await test('18 cases, 100 seeds each, every action can be restored; with and without clues',()=>{
  assert.equal(CASES.length,18);
  for (let stage=0;stage<CASES.length;stage++) for(let i=1;i<=100;i++) solve(setup(stage,i*1871),i%2===0);
});
await test('sequential unlocks, retry, replays and stars',()=>{
  let g=new YardGame();

  for(let k=0;k<CASES.length;k++){

    assert.equal(g.open(k+1),false);assert.equal(g.view().progress,k);
    const before=g.serialize();g.retry();assert.equal(before,g.serialize());
    solve(g);
    const won=g.serialize();g.tap(1);g.tool();g.hint();assert.equal(g.serialize(),won);
    g=restored(g);if(k+1<CASES.length)assert(g.open(k+1));
  }
  assert.equal(g.view().progress,18);assert(g.open(0));g.hint();g.retry();g.hint();
  g.tap(g.view().focus);assert.equal(g.view().progress,18);assert.equal(g.view().stamps[0],2);
});
await test('answers follow what players can actually see for 300 layouts',()=>{
  for(let seed=10000;seed<10300;seed++) {
    for (const stage of [5,7,11,17]){
      const {cells,answer}=makePuzzle(stage,seed);
      const tag=stage===5?'flower':stage===7?'frog':stage===11?'shell':'window';
      const actual=Array.from(cells[0].keys()).filter(i=>cells.every(c=>c[i]===tag));
      assert.deepEqual(actual,clone(answer).sort((a,b)=>a-b));
    }
    const {cells:[grid],answer:[index]}=makePuzzle(6,seed);
    assert.equal(grid[index],'boat');
    assert.equal(Math.floor(index/4)*4,grid.indexOf('east'));
    assert.equal(index%4,grid.indexOf('south'));
    const {cells:[fish],answer}=makePuzzle(8,seed);
    assert.equal(fish[answer[0]],'fish_left');assert.equal(fish[answer[1]],'fish_right');
    const walk=makePuzzle(9,seed);
    for(const [i,n] of walk.answer.entries()){
      const count=walk.answer.filter(k=>Math.abs(n%4-k%4)+Math.abs((n>>2)-(k>>2))===1).length;
      assert.equal(count,i===0||i===walk.answer.length-1?1:2);
    }
    const {cells:[signs],answer:[door]}=makePuzzle(13,seed);
    let cursor=signs.findIndex(s=>s.startsWith('start_'));
    let steps=0;
    while(signs[cursor]!=='door'){
      cursor+=({east:1,south:4,west:-1,north:-4})[signs[cursor].split('_')[1]];
      assert(++steps<16);
    }
    assert.equal(cursor,door);
  }
});
await test('lamp board has exactly one parity solution, hints undo mistakes',()=>{
  const patterns=new Set();
  for(let mask=0;mask<512;mask++){
    const indices=Array.from({length:9},(_,i)=>i);
    const presses=indices.filter(i=>mask&(1<<i));
    patterns.add(indices.map(i=>+litAt(i,presses)).join(''));
  }
  assert.equal(patterns.size,512);
  const g=setup(14);
  for(let n=0;n<9;n++)g.tap(n);
  for(let n=0;n<10&&!g.view().won;n++){
    g.hint();g.hint();g.tap(g.view().focus);
  }
  assert(g.view().won);assert(g.view().images.every(s=>s==='on'));
});
await test('memory and reverse sequences hide on cancel, previews block input, partial progress persists',()=>{
  for(const k of [4,10,16]){
    const g=setup(k);
    const before=g.serialize();
    g.tap(0);assert.equal(g.serialize(),before);
    g.tool();assert(g.view().preview);g.hint();g.tap(2);assert.equal(before,g.serialize());
    g.cancelPreview();g.tick();assert(!g.view().preview);
    observe(g);g.hint();g.hint();g.tap(g.view().focus);
    const copy=restored(g);
    for(let n=0;n<4&&!copy.view().won;n++){copy.hint();copy.tap(copy.view().focus);}
    assert(copy.view().won);
  }
});
await test('wrong taps, duplicates, repeat probes, crossed paths and invalid coordinates',()=>{
  const m=setup(2);m.hint();m.hint();const target=m.view().focus;m.tap(target);m.tap(target);
  assert.equal(m.view().picked.length,1);
  m.tap(m.view().images.indexOf('cap_three'));assert.equal(m.view().misses,1);
  const g=setup(9);g.hint();g.hint();const first=g.view().focus;g.tap(first);g.tap(first);
  assert.equal(g.view().picked.length,0);const baseline=g.serialize();
  for(const n of [-1,10.5,55,NaN,Infinity])g.tap(n);
  assert.equal(baseline,g.serialize());
  const e=setup(3);const i=makePuzzle(3,42).answer[0];
  assert.equal(e.tap(i),'tool');assert.equal(e.tap(i),'stamp');
});
await test('invalid saves rejected atomically and previous state survives',()=>{
  const g=setup(5);
  const before=g.serialize();
  for(const partial of [{stage:18},{stage:6},{selected:[1,1]},{seed:0},{version:4},{phase:25},{hints:3},
    {seen:[-1]},{stamps:[99]},{stage:-1},{won:true}]){
    assert(!g.restore(JSON.stringify({...JSON.parse(before),...partial})));
  }
  for(const raw of ['null','[]','{}','{'])assert(!g.restore(raw));
  assert.equal(before,g.serialize());restored(g);
});
await test('phone, landscape, split, tablet, double and triple creases, safe bounds and touch targets',()=>{
  const safe={left:8,right:8,top:32,bottom:18};
  const dims=[[240,420],[280,520],[320,520],[350,760],[390,844],[844,390],[680,490],[780,820],[975,789],[1440,960],
    [1000,800,[{x:490,y:0,width:20,height:800}]],
    [1200,820,[{x:399,y:0,width:6,height:820},{x:805,y:0,width:7,height:820}]],
    [850,1040,[{x:0,y:500,width:850,height:38}]]];
  for(const [w,h,folds=[]] of dims){
    const l=arrange(w,h,safe,folds);
    if(w<260){assert(l.small);continue;}
    const b=l.puzzle,r=l.rail;
    assert.equal(b.width,b.height);assert(b.width*.832/4>=44);assert(r.x>=8&&r.y>=32);
    assert(r.x+r.width<=w-8&&r.y+r.height<=h-18);
    if(!l.wide){assert(b.x>=0 && b.x+b.width<=r.width && b.y+b.height+l.gap+l.controls<=l.content);}
    if(l.wide){
      assert(b.x>=8&&b.x+b.width<=w-8&&b.y>=32&&b.y+b.height<=h-18);
      assert(!overlap(b,r));for(const fold of folds)assert(!overlap(b,fold)&&!overlap(r,fold));
    }
    if(folds.length)assert(l.wide);
  }
  function overlap(a,b){return a.x<b.x+b.width&&a.x+a.width>b.x&&a.y<b.y+b.height&&a.y+a.height>b.y;}
});
await test('fold events translate screen px to local vp, restore bars, detach listeners',async()=>{
  let info;
  const observer=new api.YardWindow();
  await observer.attach({},px=>px/density,(insets,hinges)=>{info={insets,hinges}},()=>visible=true);
  assert.equal(info.hinges[0].x,400);assert.equal(info.insets.top,30);assert.equal(info.insets.bottom,22);
  density=4;windowHandlers.get('windowSizeChange')();assert.equal(info.hinges[0].x,200);
  for (status of [3,13,21,22,23,0,1,2,11,12]){
    displayHandlers.get('foldStatusChange')();assert.equal(info.hinges.length,[3,13,21,22,23].includes(status)?2:0);
  }
  windowHandlers.get('windowEvent')(1);assert(visible);
  observer.setDark(true);assert.equal(bars.at(-1),'#FFF2DF');
  observer.release();assert.equal(rotations.at(-1),11);assert.equal(bars.at(-1),'#original');
  assert.equal(windowHandlers.size+displayHandlers.size,0);
});
await test('serialized native preference writes and error recovery',async()=>{
  const s=new api.YardStorage();await Promise.all([s.save({},'a'),s.save({},'b')]);
  assert.equal(await s.load({}),'b');error=true;assert(!await s.save({},'missing'));
  error=false;assert.equal(await s.load({}),'b');assert(await s.save({},'c'));
});
await test('all referenced artwork is local SVG; sound effects are WAV',()=>{
  for(let stage=0;stage<CASES.length;stage++){
    for(let seed=1;seed<40;seed++){
      for(const name of makePuzzle(stage,seed).cells.flat()){
        assert(existsSync(new URL('resources/rawfile/gamesNext/oddYard/art/'+name+'.svg',base)),name);
      }
    }
  }
  for(const name of ['tap','miss','find','tool','stamp']){
    const bytes=readFileSync(new URL('resources/rawfile/gamesNext/oddYard/audio/'+name+'.wav',base));
    assert.equal(bytes.toString('ascii',8,12),'WAVE');
  }
});
await test('native rotation, asymmetric window offsets and tabletop controls stay outside both hinges',()=>{
  const raw=[{x:0,y:1008,width:2232,height:128}];
  const first={x:1008,y:0,width:128,height:2232}, second={x:2048,y:0,width:128,height:2232};
  assert.deepEqual(clone(api.orientBands(raw,3,3184,2232,23)),[first,second]);
  assert.deepEqual(clone(api.orientBands(raw,1,3184,2232,23)),[second,first]);
  assert.deepEqual(clone(api.orientBands([first,second],3,3184,2232,23)),[first,second]);
  const l=arrange(707,773,{top:40,bottom:28,left:0,right:0},[{x:0,y:341,width:707,height:90}]);
  assert(l.wide&&l.puzzle.y+l.puzzle.height<342&&l.rail.y>=431);
  assert(l.content<=l.rail.height);
});
await test('triple posture spreads album, board and controls across three panes',()=>{
  const hinges=[{x:350,y:0,width:45,height:776},{x:712,y:0,width:45,height:776}];
  const layout=arrange(1107,776,{top:34,bottom:28,left:0,right:0},hinges);
  assert(layout.album.width>0&&layout.album.x+layout.album.width<=350);
  assert(layout.puzzle.x>395&&layout.puzzle.x+layout.puzzle.width<712);
  assert(layout.rail.x>=757&&layout.rail.width>=300);
});
await test('multi-phase clues require observation and still allow comparisons after a full cycle',()=>{
  for(const k of [5,7,11,17]){
    const g=setup(k);const p=makePuzzle(k,42);
    g.tap(p.answer[0]);assert(!g.view().won);assert.equal(g.view().picked.length,0);
    for(let n=1;n<p.cells.length;n++)g.tool();
    g.tool();
    const h=restored(g);
    for(const index of p.answer)h.tap(index);
    assert(h.view().won);
  }
});
await test('rotated X7 accepts an overhanging hardware band and splits left and right',()=>{
  const bands=api.orientBands([{x:0,y:1064,width:2496,height:171}],3,2416,2210,3);
  const inVp=bands.map(f=>({x:f.x/3.125,y:f.y/3.125,width:f.width/3.125,height:f.height/3.125}));
  const l=arrange(2416/3.125,2210/3.125,{left:0,right:0,top:38,bottom:28},inVp);
  assert(l.wide&&l.puzzle.x+l.puzzle.width<341&&l.rail.x>394&&l.rail.height>600);
});
await test('toolbar has space for all three keys, uniform targets and separation from the note',()=>{
  for(const [w,h,folds] of [[250,512],[280,670],[320,682],[380,812],[844,350],[800,700],[1410,928],
      [707,773,[{x:0,y:341,width:707,height:54}]]]) {
    const l=arrange(w,h,{top:24,bottom:18,left:0,right:0},folds);
    const rail=Math.min(560,l.rail.width-28);
    const key=(rail-2*(rail<312?7:10))/3;
    const short=l.controls<148;
    const target=short?48:52;
    assert(key>=(rail<312?22+4+28+8:25+7+32+8));
    assert(target>=48);
    assert((short?60:74)+14+target<=l.controls);
    assert(48+(short?28:36)+(short?8:12)+target<=l.controls);
  }
  for(const key of ['book','retry','hint']) for(const variant of ['','_dark']){
    const raw=readFileSync(new URL('resources/rawfile/gamesNext/oddYard/art/key_'+key+variant+'.svg',base),'utf8');
    assert(raw.includes('viewBox="0 0 32 32"'));
  }
});
