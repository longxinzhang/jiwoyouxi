import { Play, around, series, clamp } from '../Play';

export class PegHill extends Play {
  id: string = 'pegHill';
  help: string = '先选一颗珠，再点直线隔一颗珠的空穴。中间的珠会被收走，不能斜跳。只剩一颗就完成。选中后金色空穴可以落子。';
  jumps(i:number,reverse:boolean=false):number[] {
    const a=this.s.cells;
    if(a[i]!==1)return [];
    return [-1,1,-5,5].filter((d:number)=>around(i,5).includes(i+d)&&around(i+d,5).includes(i+2*d)&&
      a[i+d]===(reverse?0:1)&&a[i+2*d]===0).map((d:number)=>i+2*d);
  }
  setup():void {
    const s=this.s;
    for(let attempt=0;attempt<24;attempt++){
      s.deck=[];
      s.cells=series(25).map((i:number)=>[0,4,20,24].includes(i)?-1:0);
      s.cells[12]=1;
      for(let k=0;k<Math.min(16,6+s.level);k++){
        const choices=series(25).filter((i:number)=>this.jumps(i,true).length>0);
        if(!choices.length)break;
        const i=choices[this.rand(choices.length)];
        const ends=this.jumps(i,true);
        const to=ends[this.rand(ends.length)];
        s.cells[i]=0;s.cells[(i+to)/2]=1;s.cells[to]=1;
        s.deck.unshift(to,i);
      }
      if(s.deck.length>=12)break;
    }
  }
  count():number{return this.s.cells.filter((v:number)=>v===1).length;}
  status():string{return '剩余珠子  '+this.count();}
  tap(i:number):void {
    const s=this.s;
    if(s.cells[i]===1){
      s.selected=i===s.selected?-1:i;
      if(s.selected>=0&&!this.jumps(i).length)s.note='这颗珠子暂时跳不动。';
      return;
    }
    if(s.selected<0||!this.jumps(s.selected).includes(i)){this.warn('需要隔一颗珠跳入空穴。');return;}
    this.move();
    s.cells[(i+s.selected)/2]=0;s.cells[s.selected]=0;s.cells[i]=1;s.selected=-1;
    if(this.count()===1)this.finish(true,'留下一颗珠子，挑战成功。');
    else if(!series(25).some((k:number)=>this.jumps(k).length>0))this.warn('没有可走的珠子了，可以撤销。');
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((v:number,i:number)=>{
      if(v>=0)this.tile(i,5,v?'':'○',v?'+marble':'',i===s.selected?3:this.jumps(s.selected).includes(i)?2:1);
    });
  }
}
