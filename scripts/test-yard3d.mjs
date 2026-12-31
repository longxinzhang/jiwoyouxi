import { readFileSync, readdirSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';
import { runInNewContext } from 'node:vm';
import assert from 'node:assert/strict';

const base = 'entry/src/main/ets/gamesNext/yard3d/';
const sources = ['Scene', 'Studio', '../oddYard/ui/YardLayout', 'ui/Layout',
  ...readdirSync(base+'games').filter(f=>f.endsWith('.ets')).map(f=>'games/'+f.slice(0,-4)), 'Games'];
const src = sources.map(f=>readFileSync(base+f+'.ets','utf8').replace(/^import .*$/gm,'').replace(/^export /gm,'')).join('\n');
const {makeStudio,Scene,studioLayout} = runInNewContext(stripTypeScriptTypes(src)+'\n;({makeStudio,Scene,studioLayout})');
const create = (id,n=1) => { const game=makeStudio(id); game.newRound(n); return game; };
function run(game,seconds=30,dt=.02) {
  for(let i=0;i<Math.ceil(seconds/dt)&&game.active();i++) game.advance(dt);
}

const games=readdirSync('entry/src/main/resources/rawfile/gamesNext/yard3d/icons')
  .filter(f=>!/^music|^silent/.test(f)).map(f=>f.slice(0,-4));
let peak=0,total=0;
function scene(g,aspect=1.6,dark=false) {
  const sc=new Scene();
  sc.begin(aspect,3.24,dark,1330);
  g.draw(sc);
  const data=sc.finish(),end=data[11];
  assert(end>36&&end<data.length&&end%12===0,g.id+' scene size '+end);
  assert(data.slice(0,end).every(Number.isFinite),g.id+' invalid transform');
  assert(data[6]!==0);
  peak=Math.max(peak,end/12-1);
}
for(const id of games) {
  const g=create(id);
  assert.equal(g.id,id);
  assert(g.names.length>=5);
  const track=readFileSync('entry/src/main/resources/rawfile/gamesNext/yard3d/audio/'+id+'.wav');
  assert.equal(track.toString('ascii',8,12),'WAVE');
  assert(track.length>230000 && track.length<1048576);
  for(let l=1;l<=g.names.length;l++){
    total++;
    g.newRound(l);
    const copy=create(id);
    assert(copy.restore(g.save()) && copy.save()===g.save());
    assert(!copy.restore('{}'));
    assert(!copy.restore(JSON.stringify({...g.s,selected:999})));
    assert(!copy.restore(JSON.stringify({...g.s,phase:90})));
    assert(!copy.restore(JSON.stringify({...g.s,state:[...g.s.state,2]})));
    assert.equal(copy.save(),g.save());
    scene(copy);
    assert(!copy.restore(g.save().replace('"level":'+l,'"level":-1')));
    assert(g.status() && g.labels().length<=5);
    for(const asp of [.72,1,1.36,2.36])scene(g,asp,asp>1);
    g.action(2);run(g,.14);
    assert(copy.restore(g.save()));
    g.advance(Infinity);g.advance(-1);
    for(let i=0;i<115;i++){
      if(g.s.end)break;
      g.touch(.32,.42,0,0,0);
      g.touch(.4,.7,Math.cos(i)*.31,.28,1);
      g.touch(.4,.7,Math.cos(i)*.31,.28,2);
      g.action(i%g.labels().length);
      run(g,.18,.03);
      if(i%25===0)scene(g);
      assert(g.s.state.every(Number.isFinite));
    }
    assert(copy.restore(g.save()));
    scene(copy);
  }
}
const insets={left:0,top:24,bottom:16,right:0};
const horizontal={x:0,y:401,width:820,height:17};
const first={x:350,y:0,width:14,height:910},second={x:710,y:0,width:14,height:910};
const overlap=(a,b)=>a.x<b.x+b.width&&a.x+a.width>b.x&&a.y<b.y+b.height&&a.y+a.height>b.y;
let checked=0;
function verifyWindow(w,h,folds,drive,safe){
  const l=studioLayout(w,h,safe,folds,drive);
  assert(!l.tiny,w+' x '+h);
  assert.deepEqual([l.view.x,l.view.y,l.view.width,l.view.height],[0,0,w,h]);
  assert(l.frame.width>0&&l.frame.height>0);
  const areas=[l.title,l.tools,...(drive?[l.left,l.right]:[l.dock])];
  for(const p of [l.pane,l.cue,...areas]){
    assert(p.x>=safe.left-.01 && p.y>=safe.top-.01 && p.x+p.width<=w-safe.right+.01 && p.y+p.height<=h-safe.bottom+.01,JSON.stringify([w,h,p]));
    for(const f of folds)assert(!overlap(f,p),JSON.stringify([f,p]));
  }
  for(const [i,p] of areas.entries())for(const other of areas.slice(i+1)){
    assert(!overlap(p,other),JSON.stringify([w,h,p,other]));
  }
  assert(l.tools.width>=44&&(drive?l.left.width>=98&&l.right.width>=108:l.dock.height>=44));
  checked++;
}
for(const [w,h,folds=[]] of [[320,568],[390,844],[568,320],[640,360],[872,420],[800,800],
    [780,890,[first]],[820,824,[horizontal]],[1080,829,[first,second]],[1280,800],[800,1280]]){
  for(const drive of [true,false])verifyWindow(w,h,folds,drive,insets);
}
for(const w of [320,361,390,430,515,623,644,705,744,890,935,1110,1364,1850]){
  for(const h of [320,374,403,517,643,840,1020]){
    for(const drive of [false,true])for(const edge of [0,24])verifyWindow(w,h,[],drive,{left:edge,top:18,bottom:15,right:0});
  }
}
assert(studioLayout(192,211,insets,[],true).tiny);
console.log('Edge to edge and independent touch targets:',checked,'layouts');
console.log('3D scene, audio, restoration and layout checks:',games.length,'games,',total,'stages, peak',peak,'commands');
const golfInputs=[[[0,0]],[[0,2]],[[0,2]],[[0,2]],[[0,-4],[-14,0],[0,0]],[[-1,2]],[[0,2]],[[3,6]],[[-3,5]]];
for(const [i,shots] of golfInputs.entries()){
  const golf=create('chickGolf',i+1);
  for(const [a,b] of shots) {
    for(let k=0;k<Math.abs(a);k++)golf.action(a<0?0:4);
    for(let k=0;k<Math.abs(b);k++)golf.action(b<0?1:3);
    golf.action(2);run(golf,8);
  }
  assert(golf.s.end===1 && golf.s.master,'golf '+(i+1));
}
const water=create('chickGolf',3);
for(let i=0;i<6;i++)water.action(4);
water.action(2);run(water,6);
assert.equal(water.cue,'splash');
assert.equal(water.s.state[0],0);
assert.equal(water.s.state[1],4);
assert.equal(water.s.moves,1);
const miss=create('chickGolf');
for(let i=0;i<8;i++){
  miss.touch(.25,.1,0,0,0);miss.touch(.3,.22,.39,.12,2);run(miss,8);
}
assert.equal(miss.s.end,2);
console.log('Golf: 9/9, strokes and limit passed');
for(let level=1;level<=6;level++) {
 const race=create("cushionKart",level), idle=create("cushionKart",level);
 race.action(2);idle.action(2);run(idle,60);
 for(let i=0;i<500&&race.active();i++){
   const a=race.s.state, idx=race.s.objects.findIndex((taken,j)=>!taken&&race.distance(j)>a[0]+1);
   if(idx!==-1){
     const target=race.lane(idx)+(race.obstacle(idx)?(race.lane(idx)>0?-2.1:2.1):0);
     if(target/2.1+1!==race.s.selected)race.action(target/2.1+1<race.s.selected?0:4);
   }
   if(!a[4]&&a[3]>=35)race.action(2);
   else if(!a[4]&&!a[5]&&Math.abs(race.route.bend(a[0]))>.17)race.action(1);
   race.advance(.1);
 }
 assert(race.s.master && race.s.state[8]>0 && race.s.elapsed<29);
 assert.equal(idle.s.end,level===1?1:2);
}
console.log('Kart: six two-lap wins, overtaking and missed podium checks passed');
for(let level=1;level<=10;level++){
  const b=create('bubblePath',level);
  for(let step=0;step<850&&!b.s.end;step++){
    const a=b.s.state;
    b.touch(.4,.6,0,0,0);b.touch(.4,.4,(b.center(a[1]+1)-a[0])*.115,-.15,1);
    b.advance(.05);
  }
  assert(b.s.master && b.s.state[7]===b.s.objects.length);
  assert.equal(b.s.state[6],b.mid);
}
const fall=create("bubblePath",2);
for(let step=0;step<150&&!fall.s.end;step++){
  fall.touch(.2,.7,.33,0,1);fall.advance(.05);
}
assert.equal(fall.s.end,2);
const saved=create('bubblePath');
saved.action(1);run(saved,4.15);saved.action(2);
assert.equal(saved.s.state[6],saved.mid);
saved.touch(.24,.12,.24,0,1);run(saved,2);
assert.equal(saved.s.state[5],2);
assert.equal(saved.s.state[1],saved.mid);
console.log('Bubble: all 10 trails, collectible stars, checkpoint recovery and falls passed');
for(let l=1;l<=12;l++){
  const g=create('lensGarden',l);
  for(const [i,code] of g.route.entries()){
    assert.equal(g.s.selected,i);
    let valid=0;
    for(let j=0;j<16;j++){
      if(g.bridge.distance(j%8*Math.PI*.25,Math.atan(j<8?.47:1.06))<.04)valid++;
    }
    assert.equal(valid,1);
    if(!g.connected){g.action(2);assert.equal(g.s.phase,0);g.action(3);assert(g.s.note);}
    for(let k=0;k<7&&!g.connected;k++){
      const diff=((code-g.s.state[0])%8+8)%8;
      if(diff!==0)g.action(diff<=4?4:0);
      else g.action(1);
      run(g,1);
    }
    assert(g.connected);
    g.action(2);run(g,.4);scene(g);
    const snap=g.save();assert(g.restore(snap));
    run(g,2);
  }
  assert.equal(g.s.end,1);
  assert.equal(g.s.master,g.s.moves<=4);
}
console.log('Lens: unique projection for all 36 bridges and 12 complete walks passed');
for(let l=1;l<=9;l++){
  const b=create('nightBistro',l);
  const delay=[1.46,2.09,2.65];
  b.action(4);
  assert.equal(b.s.moves,0);
  let count=0;
  for(const r of b.s.objects){
    for(const food of b.recipe){
      const key=[0,1,3][food];
      b.action([1,3,0][food]);
      assert.equal(b.s.selected,-1);
      b.action(key);b.action(2);
      assert.equal(b.s.selected,food);
      run(b,delay[food]);
      assert.equal(b.meterColor(),'#51ED88');
      scene(b);
      b.action(2);
      count++;
    }
    b.action(4);run(b,.85);
  }
  assert(b.s.master && b.s.end===1 && count===b.s.state[8]);
}
const burnt=create('nightBistro');
burnt.action(0);run(burnt,5);
assert.equal(burnt.s.state[5],1);
assert.equal(burnt.s.selected,-1);
run(burnt,95);
assert.equal(burnt.s.end,2);
console.log('Bistro: all 9 shifts, 10 recipes, early lift, heat, burnt food and closing time passed');

const musicSource=readFileSync(base+'platform/Soundtrack.ets','utf8')
  .replace(/^import .*$/gm,'').replace(/^export /gm,'');
let notify,plays=0,stops=0,closed=0,releases=0;
const pool={
  on(name,fn){if(name==='loadComplete')notify=fn;},
  async load(){notify(4);return 4;},
  async play(key,options){assert.equal(key,4);assert.equal(options.loop,-1);return ++plays;},
  async stop(){stops++;},async release(){releases++;}
};
const Context=runInNewContext(stripTypeScriptTypes(musicSource)+'\n;Soundtrack',{
  canIUse:()=>true,console,
  media:{createSoundPool:async()=>pool},
  audio:{StreamUsage:{STREAM_USAGE_GAME:1},AudioRendererRate:{RENDER_RATE_NORMAL:0}},
  YardAudio:class {init(){}setEnabled(){}async release(){}}
});
const song=new Context();
await song.init({resourceManager:{async getRawFd(){return {fd:2,offset:1,length:112000};},async closeRawFd(){closed++;}}},'nightBistro');
// A different effect can finish loading between a paused restore and the first play.
notify(9);song.configure(true,true);await new Promise(resolve=>setImmediate(resolve));
assert.equal(plays,1);
song.configure(false,false);song.configure(true,true);await new Promise(resolve=>setImmediate(resolve));
assert.equal(plays,2);
song.configure(false,true);song.configure(true,true);song.configure(false,false);
await new Promise(resolve=>setImmediate(resolve));
await song.release();
assert.equal(closed,1);assert.equal(stops,plays);assert.equal(releases,1);
console.log('Soundtrack: delayed callbacks, pause, resume, rapid mute and descriptor release passed');

const live=create('cushionKart');
live.press(2,true); live.press(2,false); live.press(0,true);
run(live,.08);live.press(0,false);assert.equal(live.s.selected,0);
live.press(4,true);run(live,.17);assert.equal(live.s.selected,1);
live.press(1,true);live.press(1,false);run(live,.2);
assert.equal(live.s.selected,2);
live.press(4,false);run(live,1.5);
const fast=live.s.state[1];
live.press(3,true);run(live,.7);assert(live.s.state[1]<fast*.51);
live.cancel();run(live,.6);assert(live.s.state[1]>3);
const roll=create('bubblePath');
roll.steer(.2,-.77);run(roll,.38);
assert(roll.s.state[0]>0&&roll.s.state[1]>.35);
roll.steer(0,0);const initial=roll.s.state[3];run(roll,.15);
assert(roll.s.state[3]>0&&roll.s.state[3]<initial);
roll.press(2,true);roll.steer(.7,-.4);run(roll,.12);
assert.equal(roll.s.state[3],0);
roll.press(2,false);roll.steer(0,-.9);run(roll,.08);
assert(roll.s.state[3]>0);
roll.cancel();run(roll,2);
assert(roll.s.state[3]<.01);
console.log('Continuous steering, lateral hold, braking and thumb release passed');

for(const aspect of [.47,.99,1.45,2.22]){
  const pan=create('nightBistro');
  scene(pan,aspect);
  const tap=(x,y,z)=>{
    pan.touch(.5+x/(aspect*pan.span),.5-((y-1.8)*.918-(z-.25)*.397)/pan.span,0,0,2);
  };
  tap(-1.48,pan.rackY+.16,pan.rackZ);
  assert.equal(pan.s.selected,0);
  run(pan,1.59);
  tap(-1.1,1.56,1.49);assert.equal(pan.s.state[2],1);
  tap(1.1,1.35,1.49);assert.equal(pan.s.moves,1);
  const sc=new Scene();
  const box=studioLayout(900,403,insets,[],false).frame;
  sc.begin(900/403,2,false,1440);
  sc.frame(box.x,box.y,box.width,box.height,900,403);
  pan.draw(sc);
  const world=sc.finish();
  assert.equal(world[12],22);
  assert(Math.abs(world[14]*403-box.height)<.001);
  assert.equal(sc.aspect,box.width/box.height);
}
console.log('Kitchen: tap ingredients, pan and plate across four frame shapes passed');
