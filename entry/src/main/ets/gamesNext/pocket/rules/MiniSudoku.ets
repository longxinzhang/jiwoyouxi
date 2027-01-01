import { Play, around, series, clamp } from '../Play';

export class MiniSudoku extends Play {
  id: string = 'miniSudoku';
  help: string = '点空格再选数字，或直接点选下一格。每行、每列和每个 2×2 小宫都要有 1 到 4，各用一次。底色较深的格子是已知数，数字冲突会标红。';

  setup(): void {
    const s = this.s;
    const order = this.shuffled(series(4,1));
    const rows = this.rand(2) ? [2,3,0,1] : [0,1,2,3];
    if (this.rand(2)) rows.reverse();
    const cols = this.rand(2) ? [1,0,3,2] : [0,1,2,3];
    if (this.rand(2)) cols.reverse();
    // Each deletion leaves just one legal choice at that step. Reversing the
    // deletion order is a constructive proof that the starter has one solution.
    for (let i = 0; i < 16; i++) {
      const row = rows[Math.floor(i/4)];
      s.cells.push(order[(2*row + Math.floor(row/2) + cols[i%4])%4]);
    }
    const candidates = this.shuffled(series(16));
    for (let i = 0; i < 16; i++) {
      const k = candidates[i];
      const v = s.cells[k];
      s.cells[k] = 0;
      if (series(4,1).filter((q: number) => !this.conflict(k,q)).length !== 1) s.cells[k] = v;
      if (s.cells.filter((x: number) => !x).length >= Math.min(11,7+s.level)) break;
    }
    s.deck = s.cells.slice();
    s.selected = s.cells.indexOf(0);
  }

  region(i: number): number { return Math.floor(i/8)*2+Math.floor(i%4/2); }

  conflict(i: number, v: number): boolean {
    return v > 0 && this.s.cells.some((a: number,k: number) => k !== i && a === v &&
      (k%4 === i%4 || Math.floor(k/4) === Math.floor(i/4) || this.region(k) === this.region(i)));
  }

  buttons(): string[] { return ['1','2','3','4','擦除']; }
  status(): string { return '剩余空格  ' + this.s.cells.filter((v: number) => !v).length; }

  tap(i: number): void {
    const s = this.s;
    if (i >= 0) {
      if (!s.deck[i]) s.selected = i;
      else this.warn('这是已知数，请选一个空格。');
      return;
    }
    if (s.selected < 0) return;
    this.move();
    const v = -i % 5;
    s.cells[s.selected] = v;
    if (this.conflict(s.selected,v)) this.warn('这个数字与同一行、列或小宫冲突。');
    else if (s.cells.every((a: number,k: number) => a>0 && !this.conflict(k,a))) this.finish(true,'四个小宫都填好了。');
    else if (v && s.cells.includes(0)) s.selected = s.cells.indexOf(0);
  }

  draw(): void {
    const s = this.s;
    s.cells.forEach((v: number,i: number) => {
      const zone = this.region(i);
      this.part(i,12+(i%4)*83+(zone%2)*8,12+Math.floor(i/4)*83+Math.floor(zone/2)*8,79,79,
        v ? String(v) : '','',this.conflict(i,v) ? 5 : i === s.selected ? 2 : s.deck[i] ? 4 : v ? 3 : 1,35);
    });
  }
}
