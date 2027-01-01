import { Play, around, series, clamp } from '../Play';

export class FloralCode extends Play {
  id: string = 'floralCode';
  help: string = '花店藏了一束由四种不同花材组成的花。依次点下方花材，满四朵自动试配。每行右边先报位置也对的数量，再报花材对但位置不对的数量。七次内猜中整束。';
  allowUndo: boolean = false;
  setup(): void {
    this.s.deck=this.shuffled(series(6)).slice(0,4);
    this.s.note='点下方的花材，选四种不同的。';
  }
  buttons(): string[] { return ['取回一朵','清空本行']; }
  status(): string { return '还可试配  '+(7-this.s.steps)+' 次'; }
  tap(i: number): void {
    const s=this.s;
    if (i===-1) { s.path.pop(); return; }
    if (i===-2) { s.path=[]; return; }
    if (s.path.includes(i)) { this.warn('这朵已经放进花束了。'); return; }
    s.path.push(i);
    if (s.path.length!==4) return;
    this.move();
    const exact=s.path.filter((v:number,j:number)=>v===s.deck[j]).length;
    const misplaced=s.path.filter((v:number)=>s.deck.includes(v)).length-exact;
    s.cells.push(...s.path,exact,misplaced);
    s.path=[];
    if (exact===4) this.finish(true,'花束配好了！',1500-s.steps*120);
    else if (s.steps>=7) {
      const names=['小花','叶子','红菇','星星','嫩芽','月饼'];
      this.finish(false,'正确顺序是 '+s.deck.map((n:number)=>names[n]).join('、')+'。');
    } else s.note='位置正确 '+exact+' 朵，花材正确但放错位置 '+misplaced+' 朵。';
  }
  draw(): void {
    const icons=['flower','leaf','cap_three','star','bud','cake_moon'];
    const s=this.s;
    this.part(-1,16,4,182,23,'试配记录','',0,15);
    this.part(-1,202,4,72,23,'全对','',0,15);
    this.part(-1,274,4,72,23,'错位','',0,15);
    for (let r=0;r<7;r++) {
      for (let j=0;j<4;j++) {
        const k=r<s.steps?s.cells[r*6+j]:r===s.steps?s.path[j]:-1;
        this.part(-1,20+j*45,28+r*38,42,36,'',k>=0?icons[k]:'',r===s.steps?2:1);
      }
      for(let j=0;j<2;j++)this.part(-1,208+j*72,28+r*38,60,36,
        r<s.steps?String(s.cells[r*6+4+j]):'·','',r<s.steps?j===0?3:5:4);
    }
    icons.forEach((v:string,j:number)=>this.part(j,4+j*59,298,55,56,'',v,s.path.includes(j)?4:1));
  }
}
