import { Play, around, series, clamp } from '../Play';

export class KeyMaze extends Play {
  id: string = 'keyMaze';
  help: string = '从左上角出发，点邻格或用方向键行走。先拿钥匙再到右下角的家。深色墙不能穿过，圆点会标记走过的路。';
  bit(d:number):number{return d===-6?1:d===1?2:d===6?4:8;}
  route(a:number,b:number):number[] {
    const parent=new Array<number>(36).fill(-1);
    parent[a]=a;
    const list=[a];
    for(let k=0;k<list.length;k++){
      const p=list[k];
      for(const n of around(p,6))if(parent[n]<0&&(this.s.cells[p]&this.bit(n-p))){
        parent[n]=p;list.push(n);
      }
    }
    const steps:number[]=[];
    for(let i=b;i!==a;i=parent[i])steps.unshift(i);
    return steps;
  }
  setup():void {
    const s=this.s;
    const seen=[0];const stack=[0];
    s.cells=new Array<number>(36).fill(0);
    while(stack.length){
      const p=stack[stack.length-1];
      const options=around(p,6).filter((i:number)=>!seen.includes(i));
      if(!options.length){stack.pop();continue;}
      const next=options[this.rand(options.length)];
      seen.push(next);stack.push(next);
      s.cells[p]+=this.bit(next-p);
      s.cells[next]+=this.bit(p-next);
    }
    s.tool=1+this.rand(34);s.selected=0;
    s.deck=this.route(0,s.tool).concat(this.route(s.tool,35));s.path=[0];
  }
  status():string{return (this.s.phase?'带钥匙回家':'先取钥匙')+'   '+this.s.steps+' 步';}
  buttons():string[]{return ['← 左','↑ 上','↓ 下','→ 右'];}
  mastered():boolean{return this.s.steps<=this.s.deck.length+8;}
  tap(i:number):void {
    const s=this.s;
    const to=i<0?s.selected+[-1,-6,6,1][-i-1]:i;
    if(!around(s.selected,6).includes(to)||!(s.cells[s.selected]&this.bit(to-s.selected))){
      this.warn('这里有墙，试试别的方向。');return;
    }
    this.move();s.selected=to;
    if(!s.path.includes(to))s.path.push(to);
    if(to===s.tool){s.phase=1;this.effect='pop';s.note='钥匙到手，找到回家的路吧。';}
    if(to===35){
      if(s.phase)this.finish(true,'开门到家，最短路线 '+s.deck.length+' 步。');
      else s.note='门还锁着，先去取钥匙。';
    }
  }
  draw():void {
    const s=this.s;
    this.part(-1,10,10,340,340,'','',1);
    for(let i=0;i<36;i++){
      const x=12+i%6*56,y=12+Math.floor(i/6)*56;
      const icon=i===s.selected?'chick':i===35?'window':!s.phase&&i===s.tool?'+key':'';
      this.part(i,x,y,55,55,icon||!s.path.includes(i)?'':'·',icon,0,30);
      if(!(s.cells[i]&2))this.part(-1,x+53,y-2,5,59,'','',12);
      if(!(s.cells[i]&4))this.part(-1,x-2,y+53,59,5,'','',12);
    }
    this.part(-1,9,9,5,340,'','',12);this.part(-1,9,9,340,5,'','',12);
  }
}
