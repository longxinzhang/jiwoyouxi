import { Play, around, series, clamp } from '../Play';

export class MentalDash extends Play {
  id: string = 'mentalDash';
  help: string = '点开始后，45 秒内算对十笔小账。选错可继续试，每次错扣两秒。先是加减法，再试试乘法。';
  realTime:boolean=true;
  period:number=100;
  setup():void {this.deal();}
  deal():void {
    const s=this.s;
    const op=this.rand(s.steps<4?2:3);
    const a=op===2?2+this.rand(8):10+this.rand(25);
    const b=1+this.rand(op===1?Math.min(12,a):9);
    const value=op===0?a+b:op===1?a-b:a*b;
    s.values=[a,op,b,value];
    const pool=series(19,Math.max(0,value-9)).filter((n:number)=>n!==value);
    s.cells=this.shuffled(this.shuffled(pool).slice(0,3).concat([value]));
  }
  buttons():string[]{return this.s.phase?[]:['开始记账'];}
  status():string{return '答对 '+this.s.steps+' / 10   剩 '+Math.ceil(45-this.s.elapsed)+' 秒';}
  motionKey():number{return Math.floor(this.s.elapsed);}
  mastered():boolean{return this.s.tool<=1;}
  tick(dt:number):void {
    this.s.elapsed=Math.min(45,this.s.elapsed+dt);
    if(this.s.elapsed===45)this.finish(false,'时间到了，已结算 '+this.s.steps+' 笔。',this.s.score);
  }
  tap(i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;if(i<0)return;}
    if(s.cells[i]!==s.values[3]){
      s.tool++;this.warn('再算一次，扣两秒。');this.tick(2);return;
    }
    s.score+=100;s.steps++;this.effect='pop';
    if(s.steps===10)this.finish(true,'小摊的账目算清了。',s.score+5*(45-s.elapsed));
    else this.deal();
  }
  draw():void {
    const v=this.s.values;
    this.part(-1,16,15,328,112,v[0]+' '+['＋','−','×'][v[1]]+' '+v[2]+' = ?','',1,41);
    this.part(-1,17,138,Math.max(1,(45-this.s.elapsed)/45*326),9,'','',12);
    this.s.cells.forEach((val:number,i:number)=>this.part(i,16+i%2*168,162+Math.floor(i/2)*96,160,86,String(val),'',i%2?8:3,30));
  }
}
