import { Play, around, series, clamp } from '../Play';

export class HikeBag extends Play {
  id: string = 'hikeBag';
  help: string = '每件物品标着重量和价值。点选装入，再点取出。总重量不能超过背包容量，达到目标价值即可出发，最优解可能不止一种。';
  setup():void {
    const s=this.s;
    s.tool=10+this.rand(5);
    s.cells=series(8).map(()=>2+this.rand(6));
    s.deck=series(8).map(()=>3+this.rand(9));
    const best=new Array<number>(s.tool+1).fill(0);
    for(let i=0;i<8;i++){
      const w=s.cells[i];
      for(let cap=s.tool;cap>=w;cap--)best[cap]=Math.max(best[cap],best[cap-w]+s.deck[i]);
    }
    s.values=[best[s.tool]];
  }
  sum(a:number[]):number{return this.s.path.reduce((v:number,i:number)=>v+a[i],0);}
  buttons():string[]{return ['清空背包','出发'];}
  status():string{return '重量 '+this.sum(this.s.cells)+' / '+this.s.tool+'   价值 '+this.sum(this.s.deck)+' / '+this.s.values[0];}
  mastered():boolean{return this.s.phase===1;}
  tap(i:number):void {
    const s=this.s;
    if(i===-2){
      s.phase++;
      if(this.sum(s.deck)===s.values[0])this.finish(true,'这趟远足，物资价值最大！');
      else this.warn('还差 '+(s.values[0]-this.sum(s.deck))+' 点价值，试试交换物品。');
      return;
    }
    if(i===-1){this.move();s.path=[];return;}
    const pos=s.path.indexOf(i);
    if(pos<0&&this.sum(s.cells)+s.cells[i]>s.tool){this.warn('背包放不下，先取出别的物品。');return;}
    this.move();
    if(pos>=0)s.path.splice(pos,1);else s.path.push(i);
  }
  draw():void {
    const s=this.s;
    const icons=['+apple','cake_star','egg','flower','+nut','shell','parcel','cap_two'];
    for(let i=0;i<8;i++){
      const x=11+i%2*173;
      const y=16+Math.floor(i/2)*83;
      this.part(i,x,y,165,75,'','',s.path.includes(i)?2:1);
      this.part(-1,x+4,y+8,61,60,'',icons[i]);
      this.part(-1,x+66,y+8,92,27,'重 '+s.cells[i],'',s.path.includes(i)?2:1,17);
      this.part(-1,x+66,y+37,92,27,'值 '+s.deck[i],'',s.path.includes(i)?2:1,17);
    }
  }
}
