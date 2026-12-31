import { Play, around, series, clamp } from '../Play';

export class JuiceSort extends Play {
  id: string = 'juiceSort';
  help: string = '先点来源杯，再点接收杯。一次只倒最上面一份，只能倒入空杯或同一口味上方。四杯各装满一种口味就成功，字母也代表口味。';
  height(c:number):number {
    let n=0;
    while(n<3 && this.s.cells[c*3+n])n++;
    return n;
  }
  top(c:number):number {
    return this.height(c)?this.s.cells[c*3+this.height(c)-1]:0;
  }
  pour(from:number,to:number):void {
    this.s.cells[to*3+this.height(to)]=this.top(from);
    this.s.cells[from*3+this.height(from)-1]=0;
  }
  full():number {
    return series(6).filter((k:number)=>this.height(k)===3 && this.s.cells[k*3]===this.top(k) &&
      this.s.cells[k*3+1]===this.top(k)).length;
  }
  setup():void {
    const s=this.s;
    s.cells=[1,1,1,2,2,2,3,3,3,4,4,4,0,0,0,0,0,0];
    for(let step=0;step<20;step++){
      const moves:number[]=[];
      for(let a=0;a<6;a++){
        const n=this.height(a);
        if(!n || (n>=2 && s.cells[a*3+n-2]!==this.top(a)))continue;
        for(let b=0;b<6;b++){
          if(a!==b && this.height(b)<3 && this.top(b)!==this.top(a) && (n>1 || this.height(b)))moves.push(a*6+b);
        }
      }
      if(!moves.length)break;
      const pick=moves[this.rand(moves.length)];
      const a=Math.floor(pick/6);
      const b=pick%6;
      this.pour(a,b);s.deck.unshift(b,a);
    }
  }
  status():string {return '已分装  '+this.full()+' / 4';}
  tap(i:number):void {
    const s=this.s;
    const from=s.selected;
    if(from<0){if(this.height(i))s.selected=i;return;}
    if(from===i){s.selected=-1;return;}
    if(this.height(i)===3 || (this.height(i) && this.top(i)!==this.top(from))){
      s.selected=i;this.warn('已换杯，试试同口味或空杯。');return;
    }
    this.move();this.pour(from,i);s.selected=-1;
    if(this.full()===4)this.finish(true,'四杯果汁都分装好了。');
  }
  draw():void {
    for(let i=0;i<6;i++){
      const x=i%3*112+25;
      const y=16+Math.floor(i/3)*172;
      this.part(i,x,y,86,151,'','',this.s.selected===i?2:1);
      this.part(-1,x-4,y,94,9,'','',12);
      for(let j=0;j<3;j++){
        const v=this.s.cells[i*3+j];
        if(v)this.part(-1,x+6,y+99-j*43,74,41,'ABCD'.charAt(v-1),'',v+5);
      }
    }
  }
}
