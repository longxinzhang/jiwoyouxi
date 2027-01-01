import { Play, around, series, clamp } from '../Play';

export class CatFence extends Play {
  id: string = 'catFence';
  help: string = '每回合点一格草地种下树篱，小猫会沿最短的路跑一步。封住它通向边缘的所有路径即可获胜。猫咪走到最外圈就会跑掉。';
  boundary(i:number):boolean{return i<7||i>=42||i%7===0||i%7===6;}
  step():number {
    const s=this.s;
    const list=[s.selected];
    const first=new Array<number>(49).fill(-1);
    first[s.selected]=s.selected;
    for(let k=0;k<list.length;k++){
      const pos=list[k];
      if(this.boundary(pos))return first[pos];
      for(const j of around(pos,7)){
        if(!s.cells[j]&&first[j]<0){first[j]=k===0?j:first[pos];list.push(j);}
      }
    }
    return -1;
  }
  setup():void {
    const s=this.s;s.selected=24;
    s.cells=new Array<number>(49).fill(0);
    if(s.level>1){
      // Trained layouts, verified by replaying the move list against the live pathfinder.
      const layouts:number[][][]=[
        [[40,10,29,38,30,15,19,31],[25,22,9,18]],
        [[29,40,11,8,38,10,12,9],[25,22,17,14,23]],
        [[16,11,39,9,30,22,25,26],[17,38,33]],
        [[8,23,11,22,39,12,19,10],[25,38,33,30,17]],
        [[33,22,11,25,19,40,12,32],[17,45,31,46,37]],
        [[22,8,16,11,38,9,10,19],[25,32,36,44,29]],
        [[11,31,30,40,33,12,37,9],[17,26,19,32,23]],
        [[33,15,9,10,16,12,40,18],[25,38,39,30,23]],
        [[38,39,33,12,8,16,23,32],[17,26,11,20,25]],
        [[11,36,16,22,29,23,25,40],[17,38,33,46,31]],
        [[29,30,8,22,10,38,32,36],[25,18,9,14]],
        [[33,29,12,18,40,16,25,22],[17,38,39,30]],
        [[33,8,12,9,30,15,26,18],[17,38,39,24]],
        [[39,18,32,9,16,33,40,23],[17,26,31]],
        [[32,23,36,38,40,30,19,39],[17,26,11]],
        [[38,25,8,19,30,9,22,18],[17,32,23]],
        [[25,40,9,37,30,18,16,11],[17,38,33,46,31]]
      ];
      const plan=layouts[this.rand(layouts.length)];
      for(const i of plan[0])s.cells[i]=1;
      s.deck=plan[1].slice();
      return;
    }
    const turns=this.rand(4);
    for(const p of [17,31,16,30,11,39,22]){
      let i=p;
      for(let k=0;k<turns;k++)i=i%7*7+6-Math.floor(i/7);
      if(p===22)s.deck.push(i);
      else s.cells[i]=1;
    }
    s.deck.unshift(48-(s.deck[0]+24)/2);
    const permitted=series(49).filter((i:number)=>!s.cells[i]&&i!==24&&i!==s.deck[1]&&
      i!==s.deck[0]&&i!==48-s.deck[0]&&!this.boundary(i)&&!around(24,7).includes(i));
    for(const i of this.shuffled(permitted).slice(0,3))s.cells[i]=1;
  }
  mastered():boolean{return this.s.steps<=6;}
  status():string{return '种树 '+this.s.steps+' 次    守住边界';}
  tap(i:number):void {
    const s=this.s;
    if(i===s.selected||s.cells[i]){this.warn('选没有猫咪和树篱的草地。');return;}
    this.move();s.cells[i]=2;
    const next=this.step();
    if(next<0){this.finish(true,'小猫在院子里安家了。');return;}
    s.selected=next;
    if(this.boundary(next))this.finish(false,'小猫跑到了边缘。先封最开阔的路试试。');
  }
  draw():void {
    const s=this.s;
    for(let i=0;i<49;i++)this.tile(i,7,'',s.selected===i?'+kitten':s.cells[i]?'bush':'',
      s.selected===i?2:s.cells[i]===2?3:this.boundary(i)?4:1);
  }
}
