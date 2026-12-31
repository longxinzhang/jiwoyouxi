import { Play, around, series, clamp } from '../Play';

export class MatchEquation extends Play {
  id: string = 'matchEquation';
  help: string = '点亮着的火柴，再点虚位，把这一根移过去。加号和等号不动，三个数字都要完整，算式必须正确。点原位取消选取。';
  masks:number[]=[63,6,91,79,102,109,125,7,127,111];
  setup():void {
    const list:number[][]=[
      [125,63,63,6,1],
      [63,79,91,9,11],
      [125,102,102,6,1],
      [127,109,125,6,11],
      [125,127,127,6,1],
      [6,111,6,13,11],
      [6,79,79,9,11],
      [6,102,79,15,19],
      [6,111,7,8,11],
      [6,63,127,18,13],
      [79,6,79,2,4],
      [91,79,79,15,19],
      [91,79,7,8,12],
      [91,7,63,18,20],
      [109,6,102,5,1],
      [79,79,111,15,18],
      [79,111,125,8,15],
      [102,125,102,13,8],
      [102,79,125,9,11],
      [102,109,63,18,20],
      [79,6,125,1,5],
      [111,79,111,1,18],
      [125,125,125,13,8],
      [125,79,127,9,11],
      [7,125,7,13,8],
      [7,91,63,18,20],
      [127,6,63,18,20]
    ];
    const q=list[this.rand(list.length)];
    this.s.cells=q.slice(0,3);this.s.deck=q.slice(3);
  }
  status():string {return this.s.selected<0?'先选一根火柴':'选择一处虚位';}
  mastered():boolean{return !this.s.undos&&this.s.steps===1&&this.s.tool===0;}
  lit(i:number):boolean{return !!(this.s.cells[Math.floor(i/7)]&(1<<(i%7)));}
  tap(i:number):void {
    const s=this.s;
    if(this.lit(i)){s.selected=i===s.selected?-1:i;return;}
    if(s.selected<0){this.warn('先选一根橙色火柴。');return;}
    const a=s.cells.slice();
    const from=s.selected;
    a[Math.floor(from/7)]-=1<<(from%7);
    a[Math.floor(i/7)]+=1<<(i%7);
    s.selected=-1;
    const n=a.map((v:number)=>this.masks.indexOf(v));
    if(n.includes(-1)||n[0]+n[1]!==n[2]){
      s.tool++;this.warn(n.includes(-1)?'有数字缺了一笔，火柴已还原。':'等式还不对，换个位置。');return;
    }
    this.move();s.cells=a;this.finish(true,n[0]+' + '+n[1]+' = '+n[2]+'，等式成立。',Math.max(100,1000-s.tool*50));
  }
  draw():void {
    for(let d=0;d<3;d++){
      const x=9+d*126;
      for(let k=0;k<7;k++){
        const vertical=![0,3,6].includes(k);
        const i=d*7+k;
        const xx=x+[20,59,59,20,0,0,20][k];
        const yy=[53,77,171,244,171,77,148][k];
        this.part(i,xx,yy,vertical?31:50,vertical?70:42);
        const c=this.s.selected===i?3:this.lit(i)?6:1;
        this.part(-1,xx+(vertical?8:0),yy+(vertical?0:14),vertical?15:50,vertical?70:14,'','',c);
        if(this.lit(i))this.part(-1,xx+(vertical?8:0),yy+(vertical?0:14),14,14,'','',13);
      }
      if(d<2)this.part(-1,x+90,141,35,60,d?'=':'+','',0,30);
    }
    this.part(-1,24,292,312,44,'只移动一根','',4,18);
  }
}
