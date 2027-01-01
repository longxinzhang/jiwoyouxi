import { Play, around, series, clamp } from '../Play';

export class DropFour extends Play {
  id: string = 'dropFour';
  help: string = '你用深色棋子。点一列，棋子落到该列最低的空位。两方轮流落子，横、竖或斜线先连成四颗就赢。金色标记是电脑刚走的位置。';
  setup():void {this.s.cells=new Array<number>(42).fill(0);}
  status():string {return '你执深子   第 '+(this.s.steps+1)+' 手';}
  mastered():boolean{return this.s.steps<=12;}
  hole(x:number):number {for(let i=35+x;i>=0;i-=7)if(!this.s.cells[i])return i;return -1;}
  line(i:number,side:number):boolean {
    const dx=[1,0,1,1];const dy=[0,1,-1,1];
    for(let k=0;k<4;k++){
      let sum=1;
      for(const d of [-1,1]){
        let x=i%7;let y=Math.floor(i/7);
        while(true){
          x+=d*dx[k];y+=d*dy[k];
          if(x<0||x>=7||y<0||y>=6||this.s.cells[y*7+x]!==side)break;
          sum++;
        }
      }
      if(sum>=4)return true;
    }
    return false;
  }
  drop(i:number,side:number):boolean {
    const s=this.s;s.cells[i]=side;
    if(side===2)s.selected=i;
    if(this.line(i,side))this.finish(side===1,side===1?'四子连成一线！':'电脑先连上了四子。');
    else if(!s.cells.includes(0))this.finish(false,'棋盘已满，这局平手。',300);
    return !!s.end;
  }
  tap(i:number):void {
    const pos=this.hole(i%7);
    if(pos<0){this.warn('这列满了。');return;}
    this.move();
    if(this.drop(pos,1))return;
    const choices=series(7).map((x:number)=>this.hole(x)).filter((p:number)=>p>=0);
    const win=choices.find((p:number)=>this.line(p,2));
    const block=choices.find((p:number)=>this.line(p,1));
    const reply=win!==undefined?win:block!==undefined&&(this.s.level>1||this.rand(4)>0)?block:choices[this.rand(choices.length)];
    this.drop(reply,2);
  }
  draw():void {
    this.s.cells.forEach((v:number,i:number)=>{
      this.part(i,8+i%7*49,37+Math.floor(i/7)*49,46,46,'',v===1?'+black':v===2?'+white':'',
        i===this.s.selected?2:1);
    });
    for(let k=0;k<7;k++)this.part(k,8+k*49,1,46,34,this.hole(k)>=0?'↓':'','',0,18);
  }
}
