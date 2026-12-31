import assert from 'node:assert/strict';
import vm from 'node:vm';
import {readFileSync,readdirSync} from 'node:fs';
import {stripTypeScriptTypes} from 'node:module';
const root=new URL('../entry/src/main/ets/gamesNext/',import.meta.url);
const read=n=>readFileSync(new URL(n+'.ets',root),'utf8');
const code=['oddYard/ui/YardLayout','pocket/ui/PanelLayout','pocket/ui/Strategy'].map(read).join('\n')
  .replace(/^import .*;$/gm,'').replace(/^export /gm,'');
const {arrange,panelBounds,strategy}=vm.runInNewContext(stripTypeScriptTypes(code)+'\n({arrange,panelBounds,strategy})');
const files=readdirSync(new URL('pocket/rules/',root)).filter(n=>n.endsWith('.ets'));
assert.equal(files.length,55);
const tips=new Set();
for(const file of files){
  const id=file[0].toLowerCase()+file.slice(1,-4);
  const tip=strategy(id);
  assert(tip.length>=12,id);tips.add(tip);
}
assert.equal(tips.size,files.length);
const overlaps=(a,b)=>a.x<b.x+b.width&&a.x+a.width>b.x&&a.y<b.y+b.height&&a.y+a.height>b.y;
let count=0;
for(const w of [250,260,280,304,330,355,390,424,575,610,648,700,748,844,950,1000,1110,1200,1440,1920]){
  for(const h of [245,276,289,300,340,350,389,390,415,500,620,730,846,900,960,1024,1400,1700]){
    const v={x:w/2-6,y:0,width:12,height:h};
    const horizontal={x:0,y:h/2-8,width:w,height:16};
    const left={x:w/3-7,y:0,width:14,height:h},right={...left,x:2*w/3-7};
    for(const folds of [[],[v],[horizontal],[left,right],[right,left]]) {
      const layout=arrange(w,h,{top:24,bottom:18,left:0,right:0},folds);
      if(layout.small)continue;
      const p=layout.pane;
      for(const detail of [true,false]){
        const box=panelBounds(p,detail);
        assert(box.y>=24&&box.x>=0&&box.x+box.width<=w&&box.y+box.height<=h-18);
        assert(box.x>=p.x&&box.x+box.width<=p.x+p.width);
        assert(box.y>=p.y&&box.y+box.height<=p.y+p.height);
        assert(box.width-2*box.padding>=185);
        assert(folds.every(f=>!overlaps(f,box)));
        if(!detail){
          const mainBottom=box.y+box.padding+box.heading+box.gap+(box.summary?box.summary+box.gap:0)+48+box.gap+48;
          assert(mainBottom+44+box.gap+box.padding<=box.y+box.height);
          assert(mainBottom<=p.y+p.height-50);
        }else {
          assert(box.details>=80);
          const short=panelBounds(p,true,170),long=panelBounds(p,true,840);
          assert(short.details<=170 && long.details<=405 && short.height<=long.height);
          assert(long.y+long.height<=p.y+p.height);
        }
        count++;
      }
    }
  }
}
console.log('PASS',count,'inset, compact, split, two-hinge and rotated panel layouts;',tips.size,'individual strategies');
