// Run the shipped game controller and 55 models using deterministic device ports.
// No GUI, real audio, replayed video or test-only game rules.
import assert from 'node:assert/strict';
import {readFileSync,readdirSync} from 'node:fs';
import vm from 'node:vm';
import {stripTypeScriptTypes} from 'node:module';
const base=new URL('../entry/src/main/ets/gamesNext/pocket/',import.meta.url);
const text=f=>readFileSync(new URL(f,base),'utf8');
const rules=readdirSync(new URL('rules/',base)).filter(f=>f.endsWith('.ets'));
const page=text('PocketPage.ets').split('  @Builder')[0]
  .replace('@Component','').replace('export struct PocketPage','class Controller')
  .replace(/@(State|Prop)\s*(?:@Watch\('[^']+'\)\s*)?/g,'')+'\n}';
const code=[...['../oddYard/ui/YardLayout.ets','Play.ets','Goals.ets',...rules.map(f=>'rules/'+f),'Factory.ets']
  .map(text),page].join('\n').replace(/^import [\s\S]*?;\s*$/gm,'').replace(/^export /gm,'');
let now=1798700000000,seq=0,writeOK=true;
const timers=new Map(), clocks=new Map(), saves=new Map(), writes=[];
const store={
  async put(ctx,id,data){writes.push(id);if(writeOK)saves.set(id,data);return writeOK;},
  async read(ctx,id){return saves.get(id)??'';}
};
class Ports {silence(){} play(){} release(){} setEnabled(){} setDark(){}}
const {Controller,createPlay}=vm.runInNewContext(stripTypeScriptTypes(code)+'\n({Controller,createPlay})',{
  Date:{now:()=>now},YardWindow:Ports,YardAudio:Ports,PlayStore:store,
  setInterval:(cb,ms)=>{const key=++seq;clocks.set(key,{cb,ms});return key},
  clearInterval:key=>clocks.delete(key),
  setTimeout:cb=>{const key=++seq;timers.set(key,cb);return key},clearTimeout:key=>timers.delete(key)
});
function open(id){
  const p=new Controller();p.gameId=id;p.game=createPlay(id);p.context={};p.writable=true;
  p.start(1);return p;
}
const finish=()=>new Promise(r=>setImmediate(r));
let dynamic=0;
for(const file of rules){
  const id=file[0].toLowerCase()+file.slice(1,-4);
  const p=open(id);
  assert.equal(clocks.size,0,'idle clock: '+id);
  if(p.game.realTime){
    dynamic++;
    if(id==='quickCount')p.press(p.game.s.cells.indexOf(1));
    else if(id==='sproutSnake')p.press(-4);
    else p.press(-1);
    assert.equal(clocks.size,1,id);
    const {cb,ms}=clocks.get(p.timer);
    now+=ms;cb();
    p.pause();
    const frozen=p.game.serialize();now+=1e5;cb();
    assert.equal(p.game.serialize(),frozen,id+' late tick after pause');
    assert.equal(clocks.size,0);
    p.resume();p.resume();assert.equal(clocks.size,1);
    p.widthVp=780;p.heightVp=400;p.resize();
    assert.equal(clocks.size,0);assert.equal(p.mode,'pause');
  }else{
    const item=p.frame.pieces.find(x=>x.action>=0);
    assert(item,id);p.press(item.action);
    p.pause();assert.equal(clocks.size,0);assert.equal(timers.size,0);
  }
  const prior=p.game.serialize();
  p.aboutToDisappear();
  assert(!timers.size&&!clocks.size);
  const other=createPlay(id);assert(other.restore(saves.get(id)),id);
  assert.equal(other.serialize(),prior,id);
}
assert.equal(rules.length,55);
const taps=open('threadArt');
const count=writes.length;for(let i=0;i<8;i++)taps.press(i);
assert.equal(writes.length,count);assert.equal(timers.size,1);
taps.pause();assert.equal(timers.size,0);assert.equal(writes.length,count+1);
assert.equal(saves.get('threadArt'),taps.game.serialize());
const win=open('riverBoat');
let scores=0,calls=[];
win.recordScore=()=>scores++;
win.report=async e=>{calls.push(e);return false};
for(const n of [1,-1,0,1,2,-1,1]){
  if(n>=0)win.press(n);win.press(-1);
}
await finish();assert(win.reportFailed);assert.equal(scores,1);assert.equal(calls.length,1);
const raw=saves.get('riverBoat');assert(raw.includes('pendingAt'));
win.aboutToDisappear();
const retry=new Controller();retry.game=createPlay('riverBoat');retry.context={};retry.gameId='riverBoat';
retry.report=async e=>{calls.push(e);return true};retry.recordScore=()=>scores++;
await retry.load();await finish();
assert.equal(calls.length,2);assert.equal(calls[0].sessionId,calls[1].sessionId);assert.equal(scores,1);
assert(!retry.game.s.pendingAt);assert.equal(retry.mode,'result');
await retry.load();await finish();assert.equal(calls.length,2);
writeOK=false;retry.start(2);await finish();assert(retry.failed);writeOK=true;retry.save();await finish();assert(!retry.failed);
assert(!timers.size&&!clocks.size);
console.log('PASS 55 controllers, '+dynamic+' active clocks, resize, pause, cancellation, coalesced saves and reward retries.');
