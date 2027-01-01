// Host-side algorithm and scene preparation only. This does not measure device FPS.
import assert from 'node:assert/strict';
import {readFileSync, readdirSync} from 'node:fs';
import {stripTypeScriptTypes} from 'node:module';
import {performance} from 'node:perf_hooks';
import vm from 'node:vm';
const folder=new URL('../entry/src/main/ets/gamesNext/pocket/',import.meta.url);
const rules = readdirSync(new URL('rules/',folder)).filter(s=>s.endsWith('.ets'));
const read=f=>readFileSync(new URL(f,folder),'utf8');
const code=['Play.ets',...rules.map(s=>'rules/'+s),'Factory.ets'].map(read).join('\n')
  .replace(/^import [\s\S]*?;\s*$/gm,'').replace(/^export /gm,'');
const factory=vm.runInNewContext(stripTypeScriptTypes(code)+'\ncreatePlay');
const quantile=(list,q)=>list.sort((a,b)=>a-b)[Math.floor((list.length-1)*q)];
const results=[];
for (const file of rules){
  const name=file.slice(0,-4);
  const id=name[0].toLowerCase()+name.slice(1);
  const g=factory(id);
  const steps=[],starts=[],writes=[];
  let nodes=0, bytes=0, renders=0, skips=0, opportunities=0;
  for(let run=0;run<16;run++){
    const before=performance.now();
    g.reset(run%6+1,134893*run+221);
    let frame=g.view();
    starts.push(performance.now()-before);
    assert(!g.playing(),'new round must wait for a player '+id);
    for(let i=0;i<80;i++){
      if(g.s.end)break;
      const clickables=frame.pieces.filter(p=>p.action>=0);
      const n=(run*23+i*47);
      const input=!g.playing() || i%12===0;
      const begin=performance.now();
      if(input){
        if(frame.keys.length && (g.realTime || !clickables.length || i%3===0))g.press(-1-n%frame.keys.length);
        else if(g.gesture)g.drag(40+n%285,42+(n*3)%270,i%6===0);
        else if(clickables.length)g.press(clickables[n%clickables.length].action);
      }
      let visible=input;
      if(g.playing()){
        const old=g.motionKey();
        g.effect='';g.tick(g.period/1000);
        visible ||= old<0||old!==g.motionKey()||!!g.effect||!!g.s.end||!g.playing();
        if(!visible)skips++;
        opportunities++;
      }
      if(visible){frame=g.view();renders++;}
      steps.push(performance.now()-begin);
      nodes=Math.max(nodes,frame.pieces.length);
      if(i%10===0){
        const first=performance.now();const raw=g.serialize();
        writes.push(performance.now()-first);bytes=Math.max(bytes,Buffer.byteLength(raw));
      }
    }
  }
  assert(nodes<260&&bytes<65536,id+' check scene and bounded history');
  results.push({id,inputs:steps.length,nodes,bytes,renders,skips,opportunities,
    setupP95:+quantile(starts,.95).toFixed(3),stepP95:+quantile(steps,.95).toFixed(3),
    saveP95:+quantile(writes,.95).toFixed(3)});
}
assert.equal(results.length,55);
console.log(JSON.stringify(results,null,2));
