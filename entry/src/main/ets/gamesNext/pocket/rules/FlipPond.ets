import { Play, around, series, clamp } from '../Play';

export class FlipPond extends Play {
  id: string = 'flipPond';
  help: string = '你执深子，点圆点提示处落子。横、竖、两条斜线夹住的连续浅子都会翻面。无棋可下自动让手，双方都不能走时子多者胜。';
  setup():void {
    const a=new Array<number>(36).fill(0);
    a[14]=a[21]=2;
    a[15]=a[20]=1;
    this.s.cells=a;
  }
  flips(i:number,side:number):number[] {
    const a=this.s.cells;
    const list:number[]=[];
    if(a[i])return list;
    for(let dy=-1;dy<=1;dy++)for(let dx=-1;dx<=1;dx++){
      if(!dy&&!dx)continue;
      let x=i%6+dx;
      let y=Math.floor(i/6)+dy;
      const run:number[]=[];
      while(x>=0&&x<6&&y>=0&&y<6){
        const pos=y*6+x;
        if(a[pos]===side){list.push(...run);break;}
        if(!a[pos])break;
        run.push(pos);x+=dx;y+=dy;
      }
    }
    return list;
  }
  options(side:number):number[] { return series(36).filter((p:number)=>this.flips(p,side).length>0); }
  place(i:number,side:number):void {
    const p=this.flips(i,side);
    this.s.cells[i]=side;
    p.forEach((k:number)=>{this.s.cells[k]=side;});
    this.s.selected=i;
  }
  count(side:number):number { return this.s.cells.filter((v:number)=>v===side).length; }
  status():string {return '你（深） '+this.count(1)+'   电脑（浅） '+this.count(2);}
  tap(i:number):void {
    if(!this.flips(i,1).length){this.warn('请选择标有圆点的落子位。');return;}
    this.move();
    this.place(i,1);
    for(let step=0;step<36;step++){
      const choices=this.shuffled(this.options(2));
      if(choices.length){
        let best=-1;
        let value=-1;
        for(const c of choices){
          const gain=this.flips(c,2).length + ([0,5,30,35].includes(c)?12:0);
          if(gain>value){best=c;value=gain;}
        }
        this.place(best,2);
      }
      if(this.options(1).length){
        if(!choices.length)this.s.note='电脑跳过一手，请继续。';
        break;
      }
      if(!this.options(2).length){
        this.finish(this.count(1)>this.count(2),this.status(),this.count(1)*30);
        break;
      }
    }
  }
  draw():void {
    this.s.cells.forEach((v:number,i:number)=>{
      this.tile(i,6,this.flips(i,1).length?'·':'',v===1?'+black':v===2?'+white':'',this.s.selected===i?2:3);
    });
  }
}
