import { Play, around, series, clamp } from '../Play';

export class QueenRoost extends Play {
  id: string = 'queenRoost';
  help: string = '点空地放上王后鸟，再点可移走。每行每列只能有一只，任意两只也不能处在同一条斜线上。石头只能占位，不会挡住视线。';
  setup():void {
    const s=this.s;
    const gap=this.rand(2)+2;
    const shift=this.rand(5);
    s.deck=series(5).map((r:number)=>r*5+(r*gap+shift)%5);
    s.cells=new Array<number>(25).fill(0);
    const stones=this.shuffled(series(25).filter((i:number)=>!s.deck.includes(i)));
    for(const i of stones.slice(0,Math.min(9,s.level+3)))s.cells[i]=-1;
  }
  sight(i:number,j:number):boolean {
    const dx=Math.abs(i%5-j%5);
    const dy=Math.abs(Math.floor(i/5)-Math.floor(j/5));
    return dx===0||dy===0||dx===dy;
  }
  blocked(i:number):boolean {
    return this.s.cells.some((v:number,k:number)=>v===1&&k!==i&&this.sight(i,k));
  }
  birds():number {return this.s.cells.filter((v:number)=>v===1).length;}
  status():string {return '安置王后鸟  '+this.birds()+' / 5';}
  tap(i:number):void {
    const s=this.s;
    if(s.cells[i]<0){this.warn('石头上不能筑巢。');return;}
    if(this.blocked(i)){this.warn('其他王后鸟看得见这里。');return;}
    this.move();
    s.cells[i]=1-s.cells[i];
    if(this.birds()===5)this.finish(true,'每只王后鸟都找到了安静的角落。');
    else if(!s.cells.some((v:number,k:number)=>!v&&!this.blocked(k)))s.note='没有空位了，可以移走一只再试。';
  }
  draw():void {
    this.s.cells.forEach((v:number,i:number)=>{
      this.tile(i,5,!v&&this.blocked(i)?'·':'',v<0?'pebble':v?'chick':'',v===1?2:this.blocked(i)?4:1);
      if(v>0)this.part(-1,29+i%5*67.2,6+Math.floor(i/5)*67.2,34,26,'','+crown');
    });
  }
}
