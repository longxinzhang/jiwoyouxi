import { Play, around, series, clamp } from '../Play';

export class WaterJugs extends Play {
  id: string = 'waterJugs';
  help: string = '点壶上方的加满、下方的倒空，或按方向把水倒进另一壶，倒到来源壶空或接收壶满。任意一壶恰好达到目标就完成。';
  setup():void {
    const list:number[][]=[[3,5,4],[3,5,1],[2,5,3],[4,7,5],[3,7,2],[5,8,6],[4,7,6],[5,7,4]];
    this.s.deck=list[this.rand(list.length)];
    this.s.cells=[0,0];
  }
  status():string{return '目标 '+this.s.deck[2]+' 升   操作 '+this.s.steps+' 次';}
  buttons():string[]{return ['左倒入右','右倒入左'];}
  mastered():boolean{return this.s.steps<=10;}
  tap(i:number):void {
    const s=this.s;
    const a=s.cells.slice();
    const from=i===-1?0:1;
    if(i<0){
      const amount=Math.min(a[from],s.deck[1-from]-a[1-from]);
      a[from]-=amount;a[1-from]+=amount;
    }else a[i%2]=i<2?s.deck[i]:0;
    if(a[0]===s.cells[0]&&a[1]===s.cells[1]){this.warn('这次没有水可以移动。');return;}
    this.move();s.cells=a;
    if(a.includes(s.deck[2]))this.finish(true,'正好量出了 '+s.deck[2]+' 升水。');
  }
  draw():void {
    const s=this.s;
    for(let i=0;i<2;i++){
      const x=28+i*168;
      this.part(i,x,10,136,50,'加满','',3);
      this.part(-1,x+6,74,124,212,'','',1);
      const water=168*s.cells[i]/s.deck[i];
      if(water>0)this.part(-1,x+14,276-water,108,water,'','',7);
      this.part(-1,x+16,74,104,36,s.cells[i]+' / '+s.deck[i]+' 升','',1,18);
      for(let n=1;n<s.deck[i];n++)this.part(-1,x+18,276-n*168/s.deck[i],24,3,'','',12);
      this.part(i+2,x,300,136,50,'倒空','',5);
    }
  }
}
