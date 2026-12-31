import { Play, around, series, clamp } from '../Play';

export class InkTrail extends Play {
  id: string = 'inkTrail';
  help: string = '从小鸡所在的起点划过所有白格，也可以逐格点。只走上下左右，每格只走一次。小石头不能走，往回划一格可退回。';
  gesture: boolean = true;
  setup():void {
    const s=this.s;
    const size=Math.min(23,14+s.level);
    for(let attempt=0;attempt<70;attempt++){
      const route=[this.rand(25)];
      while(route.length<size){
        const list=around(route[route.length-1],5).filter((i:number)=>!route.includes(i));
        if(!list.length)break;
        route.push(list[this.rand(list.length)]);
      }
      if(route.length>s.deck.length)s.deck=route;
      if(route.length===size)break;
    }
    s.cells=series(25).map((i:number)=>s.deck.includes(i)?1:0);
    s.path=[s.deck[0]];
  }
  status():string { return '花径  '+this.s.path.length+' / '+this.s.deck.length; }
  drag(x:number,y:number,first:boolean):void {
    const i=this.hit(x,y);
    const tail=this.s.path[this.s.path.length-1];
    if(i<0 || i===tail || !this.s.cells[i])return;
    if(first || around(tail,5).includes(i)){
      this.press(i);
      return;
    }
    // A fast swipe can skip grid samples. Fill only clear orthogonal segments,
    // never cut a corner, jump an obstacle or silently reverse a turn.
    if(i%5!==tail%5 && Math.floor(i/5)!==Math.floor(tail/5))return;
    const d=(i>tail?1:-1)*(i%5===tail%5?5:1);
    for(let k=tail+d;k!==i+d;k+=d){
      if(!this.s.cells[k]||this.s.path.includes(k))break;
      this.press(k);
    }
  }
  tap(i:number):void {
    const s=this.s;
    const last=s.path[s.path.length-1];
    if(i===last)return;
    if(s.path.length>1 && s.path[s.path.length-2]===i){this.undo();return;}
    if(!around(last,5).includes(i)||!s.cells[i]||s.path.includes(i)){this.warn('从小鸡身边的白格接着走。');return;}
    this.move();
    s.path.push(i);
    if(s.path.length===s.deck.length)this.finish(true,'一笔走完，沿途开满小花。');
    else if(!around(i,5).some((j:number)=>!!s.cells[j]&&!s.path.includes(j)))this.warn('前面没路了，退一步试试。');
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((v:number,i:number)=>{
      const p=s.path.indexOf(i);
      this.tile(i,5,'',!v?'pebble':p===s.path.length-1?'chick':p>=0?'flower':'',!v?0:p>=0?3:1);
    });
    for(let i=1;i<s.path.length;i++){
      const a=s.path[i-1];
      const b=s.path[i];
      this.part(-1,39.6+(a%5+b%5)*33.6,39.6+(Math.floor(a/5)+Math.floor(b/5))*33.6,12,12,'','',12);
    }
  }
}
