import { Play, around, series, clamp } from '../Play';

export class MagicSquare extends Play {
  id: string = 'magicSquare';
  help: string = '把一到九各用一次，横、竖和两条斜线都要等于 15。先点下方数字，再点空格。点已放的数字可取回，绿色格是固定的。';
  setup():void {
    const s=this.s;
    const a=[8,1,6,3,5,7,4,9,2];
    const flip=this.rand(2);
    const turn=this.rand(4);
    for(let i=0;i<9;i++){
      let x=i%3;let y=Math.floor(i/3);
      if(flip)x=2-x;
      for(let r=0;r<turn;r++){const t=x;x=y;y=2-t;}
      s.deck.push(a[x+y*3]);
    }
    s.path=this.shuffled(series(9)).slice(0,Math.max(1,4-s.level));
    s.cells=s.deck.map((v:number,i:number)=>s.path.includes(i)?v:0);
  }
  lines():number[][] {return [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]];}
  sums():number[] {return this.lines().map((v:number[])=>v.reduce((a:number,i:number)=>a+this.s.cells[i],0));}
  status():string{return '凑齐 15 的线  '+this.sums().filter((x:number)=>x===15).length+' / 8';}
  mastered():boolean{return this.s.steps===9-this.s.path.length&&!this.s.undos;}
  tap(i:number):void {
    const s=this.s;
    if(i>=9){if(!s.cells.includes(i-8))s.selected=i-8;return;}
    if(s.path.includes(i)){this.warn('固定格不能动。');return;}
    if(s.cells[i]){this.move();s.selected=s.cells[i];s.cells[i]=0;return;}
    if(s.selected<1){this.warn('请先选下面的数字。');return;}
    this.move();s.cells[i]=s.selected;s.selected=-1;
    if(!s.cells.includes(0)){
      if(this.sums().every((v:number)=>v===15))this.finish(true,'八条线都是十五。');
      else this.warn('再看一下各条线的和。');
    }
  }
  draw():void {
    const s=this.s;
    const sums=this.sums();
    for(let i=0;i<9;i++){
      this.part(i,55+i%3*78,10+Math.floor(i/3)*69,73,65,s.cells[i]?String(s.cells[i]):'','',s.path.includes(i)?3:1,32);
      const chosen=s.cells.includes(i+1);
      this.part(i+9,12+i%5*68,252+Math.floor(i/5)*53,61,48,chosen?'':String(i+1),'',chosen?4:s.selected===i+1?2:1,24);
    }
    for(let i=0;i<3;i++){
      this.part(-1,292,22+i*69,55,42,String(sums[i]),'',sums[i]===15?3:0);
      this.part(-1,61+i*78,217,58,29,String(sums[i+3]),'',sums[i+3]===15?3:4,16);
    }
    this.part(-1,2,10,53,35,'↘'+sums[6],'',0,15);
    this.part(-1,2,204,53,35,'↗'+sums[7],'',0,15);
  }
}
