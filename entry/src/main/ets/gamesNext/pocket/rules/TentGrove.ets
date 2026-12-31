import { Play, around, series, clamp } from '../Play';

export class TentGrove extends Play {
  id: string = 'tentGrove';
  help: string = '点草地扎营，再点收起。每顶帐篷和一棵树上下左右相邻，一对一配好。帐篷之间八个方向都不能相邻。边上数字是该行或列需要的帐篷数。';

  near(i: number, j: number): boolean {
    return i!==j && Math.abs(i%5-j%5)<=1 && Math.abs(Math.floor(i/5)-Math.floor(j/5))<=1;
  }
  setup(): void {
    const s=this.s;
    const target=Math.min(6,3+s.level);
    for (let k=0;k<80;k++) {
      s.cells=new Array<number>(25).fill(0);
      s.deck=[];
      for (const i of this.shuffled(series(25))) {
        if (s.cells[i] || s.deck.some((j: number)=>this.near(i,j))) continue;
        const choices=around(i,5).filter((j: number)=>!s.cells[j] && !s.deck.includes(j));
        if (!choices.length) continue;
        s.cells[choices[this.rand(choices.length)]]=1;
        s.deck.push(i);
        if (s.deck.length===target) return;
      }
    }
    s.deck=[0,4,12,20,24];
    s.cells=series(25).map((i: number)=>[1,3,11,21,23].includes(i)?1:0);
  }
  placed(): number[] { return series(25).filter((i: number)=>this.s.cells[i]===2); }
  count(list: number[],k: number): number {
    return list.filter((i: number)=>k<5 ? Math.floor(i/5)===k : i%5===k-5).length;
  }
  match(rest: number[],used: number[]): boolean {
    if (!rest.length) return true;
    return around(rest[0],5).some((i: number)=>this.s.cells[i]===1 && !used.includes(i) &&
      this.match(rest.slice(1),used.concat([i])));
  }
  tap(i: number): void {
    const s=this.s;
    if (s.cells[i]===1) { this.warn('树不能移动。'); return; }
    if (!s.cells[i] && this.placed().some((j: number)=>this.near(i,j))) { this.warn('帐篷之间要留出空地。'); return; }
    if (!s.cells[i] && !around(i,5).some((j: number)=>s.cells[j]===1)) { this.warn('帐篷要靠着树。'); return; }
    this.move();
    s.cells[i]=s.cells[i] ? 0 : 2;
    const placed=this.placed();
    if (placed.length===s.deck.length) {
      if (series(10).every((k: number)=>this.count(placed,k)===this.count(s.deck,k)) && this.match(placed,[])) {
        this.finish(true,'每顶帐篷都有了自己的树荫。');
      } else this.warn('再对照行列数字，别让两顶帐篷共用一棵树。');
    }
  }
  status(): string { return '营地  '+this.placed().length+' / '+this.s.deck.length; }
  draw(): void {
    const p=this.placed();
    for (let k=0;k<10;k++) {
      const n=this.count(this.s.deck,k);
      const made=this.count(p,k);
      const xy=65+k%5*57;
      this.part(-1,k<5?10:xy,k<5?xy:10,52,52,String(n),'',n===made?3:made>n?5:0);
    }
    this.s.cells.forEach((v:number,i:number)=>{
      this.part(i,65+(i%5)*57,65+Math.floor(i/5)*57,54,54,'',v===1?'+pine':v===2?'+tent':'',v?0:1);
    });
  }
}
