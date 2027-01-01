import { Play, around, series, clamp } from '../Play';

export class TileTrail extends Play {
  id: string = 'tileTrail';
  help: string = '点与空位相邻的拼板把它滑进空位。按从左到右、从上到下的顺序排好 1 到 8，空位留在右下。绿色拼板已经在自己的位置上。';
  setup():void {
    const s=this.s;
    s.cells=[1,2,3,4,5,6,7,8,0];
    let prev=-1;
    for(let k=0;k<Math.min(65,7+4*s.level);k++){
      const blank=s.cells.indexOf(0);
      const options=around(blank,3).filter((p:number)=>p!==prev);
      const i=options[this.rand(options.length)];
      s.deck.unshift(blank);
      s.cells[blank]=s.cells[i];s.cells[i]=0;
      prev=blank;
    }
    if(this.placed()===8){s.cells[8]=8;s.cells[7]=0;s.deck=[8];}
  }
  placed():number {return this.s.cells.filter((v:number,i:number)=>v===i+1).length;}
  status():string {return '归位 '+this.placed()+' / 8    已移 '+this.s.steps+' 步';}
  tap(i:number):void {
    const s=this.s;
    const k=s.cells.indexOf(0);
    if(!around(k,3).includes(i)){this.warn('只能滑动空位旁边的拼板。');return;}
    this.move();
    s.cells[k]=s.cells[i];s.cells[i]=0;
    if(this.placed()===8)this.finish(true,'拼板都排好了。');
  }
  draw():void {
    this.s.cells.forEach((v:number,i:number)=>{
      this.tile(i,3,v?String(v):'','',!v?4:v===i+1?3:1);
      if(v)this.part(-1,24+i%3*112,27+Math.floor(i/3)*112,21,21,'',v===i+1?'leaf':'bud');
    });
  }
}
