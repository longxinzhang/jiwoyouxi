import { Play, around, series, clamp } from '../Play';

export class TeaTray extends Play {
  id: string = 'teaTray';
  help: string = '每列只能拿最下面一枚。茶盘里三枚相同就会打包移走。七个位置都被占满时可以撤销或重来，打包全部十份就完成。';
  setup():void {
    const s=this.s;
    s.cells=new Array<number>(30).fill(0);
    const heights=[0,0,0,0,0];
    const pairs=this.shuffled(series(10).map((k:number)=>k%5+1));
    for(let i=0;i<10;i+=2){
      const a=pairs[i],b=pairs[i+1];
      for(const v of this.shuffled([a,a,a,b,b,b])){
        const opts=series(5).filter((x:number)=>heights[x]<6);
        const col=opts[this.rand(opts.length)];
        s.cells[col+5*(5-heights[col])]=v;heights[col]++;s.deck.push(col);
      }
    }
  }
  status():string{return '打包 '+this.s.tool+' / 10    托盘 '+this.s.path.length+' / 7';}
  mastered():boolean{return this.s.phase<=5;}
  tap(i:number):void {
    const s=this.s;
    if(s.path.length>=7){this.warn('盘子满了，请撤销。');return;}
    let k=25+i%5;
    while(k>=0&&!s.cells[k])k-=5;
    if(k<0)return;
    this.move();
    const v=s.cells[k];s.cells[k]=0;s.path.push(v);
    if(s.path.filter((a:number)=>a===v).length===3){
      s.path=s.path.filter((a:number)=>a!==v);s.tool++;this.effect='pop';
    }
    s.phase=Math.max(s.phase,s.path.length);
    if(s.tool===10)this.finish(true,'十份茶点都装好了！',1200-s.phase*40);
    else if(s.path.length>=7)this.warn('茶盘满了，撤销后换一列。');
  }
  draw():void {
    const s=this.s;
    const food=['','cake_moon','+cookie','+apple','+nut','cake_star'];
    for(let c=0;c<5;c++){
      let below=false;
      for(let y=5;y>=0;y--){
        const v=s.cells[c+5*y];
        if(v){this.part(c,33+60*c,7+44*y,55,42,'',food[v],below?4:1);below=true;}
      }
    }
    this.part(-1,7,284,346,65,'','',13);
    for(let i=0;i<7;i++)this.part(-1,14+48*i,294,44,45,'',food[s.path[i]||0],1);
  }
}
