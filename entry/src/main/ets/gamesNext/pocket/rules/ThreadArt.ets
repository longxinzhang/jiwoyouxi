import { Play, around, series, clamp } from '../Play';

export class ThreadArt extends Play {
  id: string = 'threadArt';
  help: string = '按每行左侧、每列上方的数字涂格。数字从左到右或从上到下表示连续色块的长度，两段之间至少空一格。切到标空可作标记，再点可清除。';
  setup(): void {
    const shapes = ['0101011111111110111000100','0010001110111110010000100',
      '0111010001101011000101110','0010000100111110111001010','1100011100011100011100011',
      '1010111111011100010000100','1000101010001000101010001','0111011111111110101001010'];
    const a = shapes[this.rand(shapes.length)];
    const mode = this.rand(8);
    for (let i = 0; i < 25; i++) {
      const x = mode%2 ? 4-i%5 : i%5;
      const y = mode%4 >= 2 ? 4-Math.floor(i/5) : Math.floor(i/5);
      this.s.deck.push(Number(a[mode>=4 ? x*5+y : y*5+x]));
      this.s.cells.push(0);
    }
  }
  clue(a: number[], line: number): string {
    const counts: number[] = [];
    let run = 0;
    for (let i=0; i<5; i++) {
      if (a[line<5 ? line*5+i : line-5+i*5]===1) run++;
      else if (run) { counts.push(run); run=0; }
    }
    if (run) counts.push(run);
    return counts.join(' ') || '0';
  }
  matches(k: number): boolean { return this.clue(this.s.cells,k)===this.clue(this.s.deck,k); }
  buttons(): string[] { return ['涂色','标空']; }
  activeKey(): number { return this.s.tool; }
  status(): string { return '符合线索  '+series(10).filter((v: number) => this.matches(v)).length+' / 10'; }
  tap(i: number): void {
    if (i<0) { this.s.tool=-i-1; return; }
    this.move();
    const value = this.s.tool+1;
    this.s.cells[i]=this.s.cells[i]===value ? 0 : value;
    if (series(10).every((k: number) => this.matches(k))) this.finish(true,'经纬交织，图案完成了。');
  }
  draw(): void {
    for (let k=0;k<10;k++) {
      const offset=70+k%5*56;
      this.part(-1,k<5?10:offset,k<5?offset:10,54,54,this.clue(this.s.deck,k),'',this.matches(k)?3:0,17);
    }
    this.s.cells.forEach((v: number,i: number) => {
      this.part(i,70+i%5*56,70+Math.floor(i/5)*56,53,53,v===2?'×':'',v===1?'flower':'',v===1?3:v===2?4:1);
    });
  }
}
