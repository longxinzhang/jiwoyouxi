import { Play, around, series, clamp } from '../Play';

export class Patchwork extends Play {
  id: string = 'patchwork';
  help: string = '点两格相邻的空白布面，放下一块双格布片。横片、竖片数量有限，深色空洞不能铺。点已铺的部分可整片拆下。';
  setup():void {
    const s=this.s;
    s.cells=new Array<number>(36).fill(-1);
    s.values=[0,0];
    const bag=this.shuffled(series(36));
    for(const i of bag){
      if(s.cells[i]!==-1)continue;
      const q=around(i,6).filter((k:number)=>s.cells[k]===-1);
      if(!q.length)continue;
      const j=q[this.rand(q.length)];
      s.deck.push(i,j);s.cells[i]=s.cells[j]=0;
      s.values[Math.abs(i-j)===1?0:1]++;
      if(s.deck.length>=Math.min(32,20+s.level*2))break;
    }
  }
  status():string{return '横片 '+this.s.values[0]+'   竖片 '+this.s.values[1];}
  mastered():boolean{return this.s.steps===this.s.deck.length/2&&!this.s.undos;}
  tap(i:number):void {
    const s=this.s;
    if(s.cells[i]<0)return;
    if(s.cells[i]>0){
      this.move();
      const j=s.cells[i]-1;
      s.cells[i]=s.cells[j]=0;s.selected=-1;s.values[Math.abs(i-j)===1?0:1]++;return;
    }
    if(s.selected===i){s.selected=-1;return;}
    const a=s.selected;
    if(a<0||!around(a,6).includes(i)){s.selected=i;return;}
    const dir=Math.abs(a-i)===1?0:1;
    if(!s.values[dir]){this.warn('这种方向的布片已用完。');return;}
    this.move();s.values[dir]--;
    s.cells[i]=a+1;s.cells[a]=i+1;s.selected=-1;
    if(!s.cells.includes(0))this.finish(true,'一针一线，花布缝好了。');
  }
  draw():void {
    this.s.cells.forEach((v:number,i:number)=>{
      if(v<0)return;
      if(!v){this.tile(i,6,'','',i===this.s.selected?2:1);return;}
      const a=Math.min(i,v-1);
      const h=Math.abs(i-v+1)===1;
      if(i===a)this.part(-1,14+i%6*56,14+Math.floor(i/6)*56,h?108:52,h?52:108,'','',h?7:11);
      this.part(i,14+i%6*56,14+Math.floor(i/6)*56,52,52,'',h?'flower':'leaf');
    });
  }
}
