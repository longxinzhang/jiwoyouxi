import { Play, around, series, clamp } from '../Play';

export class PieSlice extends Play {
  id: string = 'pieSlice';
  help: string = '读上方订单，按分数留出橙色饼块。点圆饼多留一块，可用下方按钮调整。分母不同时先想想同一份量能切成几块。完成六份即可。';
  setup():void {
    this.s.deck=this.shuffled(series(10));
    this.deal();
  }
  deal():void {
    const orders:number[][]=[[1,2,2],[1,3,6],[2,3,3],[1,2,8],[3,4,8],[2,4,6],[1,4,4],[3,6,4],[2,8,4],[4,6,6]];
    this.s.values=orders[this.s.deck[this.s.steps]].slice();
    this.s.selected=0;
  }
  status():string {return '订单 '+(Math.min(6,1+this.s.steps))+' / 6    要 '+this.s.values[0]+' / '+this.s.values[1]+' 张饼';}
  buttons():string[]{return ['减一块','加一块','送上桌'];}
  mastered():boolean{return this.s.tool<=1;}
  tap(i:number):void {
    const s=this.s;
    if(i!==-3){s.selected=clamp(s.selected+(i===-1?-1:1),0,s.values[2]);return;}
    if(s.selected*s.values[1]!==s.values[0]*s.values[2]){s.tool++;this.warn('份量不对，试试把分母变成总块数。');return;}
    this.move();
    if(s.steps>=6)this.finish(true,'六位客人都拿到了想要的份量。',Math.max(100,1000-50*s.tool));
    else this.deal();
  }
  draw():void {
    const s=this.s;
    this.part(0,41,9,278,278,'','+pie_'+s.values[2]+'_'+s.selected);
    this.part(-1,25,292,310,48,'共切 '+s.values[2]+' 块   已留 '+s.selected+' 块','',1,20);
  }
}
