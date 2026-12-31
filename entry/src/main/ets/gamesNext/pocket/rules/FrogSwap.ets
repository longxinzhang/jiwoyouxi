import { Play, around, series, clamp } from '../Play';

export class FrogSwap extends Play {
  id: string = 'frogSwap';
  help: string = '左边绿蛙向右走，右边金蛙向左走。点青蛙向空位迈一步，也可以跳过一只对方的青蛙。不能倒退，交换两队的位置就赢。';
  scene:string='1';
  setup():void {
    const n=this.s.level<2?2:3;
    this.s.tool=n;
    this.s.cells=series(2*n+1).map((i:number)=>i===n?0:i<n?1:-1);
    this.s.note='先让一只青蛙往中间迈一步。';
  }
  can(i:number):boolean {
    const a=this.s.cells;
    const d=a[i];
    return !!d&&(a[i+d]===0||(a[i+d]===-d&&a[i+2*d]===0));
  }
  status():string{return '两队各 '+this.s.tool+' 只   已跳 '+this.s.steps+' 步';}
  mastered():boolean{return !this.s.undos;}
  tap(i:number):void {
    const s=this.s;
    if(!this.can(i)){this.warn('只能往前走，或跳过一只对方的青蛙。');return;}
    this.move();
    const dest=s.cells.indexOf(0);
    s.cells[dest]=s.cells[i];s.cells[i]=0;s.selected=dest;
    if(s.cells.every((v:number,k:number)=>v===(k<s.tool?-1:k===s.tool?0:1)))this.finish(true,'两队都到家了！');
    else if(!s.cells.some((_v:number,k:number)=>this.can(k)))this.warn('没路了，试试撤销。');
  }
  draw():void {
    const s=this.s;
    const size=341/s.cells.length;
    this.part(-1,18,69,144,38,'绿蛙 →','',3);
    this.part(-1,198,69,144,38,'← 金蛙','',8);
    s.cells.forEach((v:number,i:number)=>{
      const x=10+i*size;
      this.part(i,x,130,size-2,114,'','',v===0?0:v===1?3:8);
      this.part(-1,x,146,size-3,64,'',v===1?'frog':v===-1?'+goldfrog':'leaf');
      this.part(-1,x,204,size-2,36,v===1?'→':v===-1?'←':'','',v===0?0:v===1?3:8,20);
    });
    this.part(-1,90,272,180,45,'空位在第 '+(s.cells.indexOf(0)+1)+' 格','',1,16);
  }
}
