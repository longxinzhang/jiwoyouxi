import { Play, around, series, clamp } from '../Play';

export class TwigTake extends Play {
  id: string = 'twigTake';
  help: string = '你和电脑轮流取树枝。点一根树枝，连同它右边同排的树枝一起取走。每回合只能取一排。拿到最后一根的一方获胜。';
  setup():void {
    const s=this.s;
    s.cells=[1+this.rand(3),2+this.rand(4),3+this.rand(4),4+this.rand(4)];
    if(!this.balance())s.cells[3]--;
    s.note='越靠左，一次取走的越多。';
  }
  balance():number {return this.s.cells.reduce((n:number,v:number)=>n^v,0);}
  remaining():number {return this.s.cells.reduce((n:number,v:number)=>n+v,0);}
  status():string{return '剩余 '+this.remaining()+' 根   轮到你';}
  tap(i:number):void {
    const s=this.s;
    const row=Math.floor(i/7);
    if(i%7>=s.cells[row])return;
    this.move();
    s.cells[row]=i%7;
    if(!this.remaining()){this.finish(true,'最后一根树枝归你了。');return;}
    const active=series(4).filter((k:number)=>s.cells[k]>0);
    const q=this.balance();
    const choice=active.find((k:number)=>(s.cells[k]^q)<s.cells[k]);
    const ai=choice!==undefined && (s.level>2||this.rand(3)>0) ? choice : active[this.rand(active.length)];
    const before=s.cells[ai];
    s.cells[ai]=choice===ai ? before^q : this.rand(before);
    s.selected=ai;
    s.note='电脑从第 '+(ai+1)+' 排取走 '+(before-s.cells[ai])+' 根。';
    if(!this.remaining())this.finish(false,'电脑拿到了最后一根。');
  }
  draw():void {
    this.s.cells.forEach((count:number,r:number)=>{
      this.part(-1,8,10+r*86,344,78,'','',this.s.selected===r?3:1);
      this.part(-1,10,28+r*86,36,40,String(count),'',0,19);
      for(let k=0;k<count;k++) this.part(r*7+k,44+k*44,12+r*86,44,74,'','+twig');
    });
  }
}
