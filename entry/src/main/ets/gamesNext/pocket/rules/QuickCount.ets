import { Play, around, series, clamp } from '../Play';

export class QuickCount extends Play {
  id: string = 'quickCount';
  help: string = '从 1 开始，按顺序点到 25。点中第一个数字开始计时，错误加两秒，已点过的数不会重复计罚。时间越短得分越高。';
  realTime:boolean=true;
  period:number=100;
  setup():void {
    this.s.cells=this.shuffled(series(25,1));
    this.s.note='点 1 开始计时。';
  }
  status():string {
    return '找 '+Math.min(25,this.s.steps+1)+'    '+this.s.elapsed.toFixed(1)+' 秒   错 '+this.s.tool+' 次';
  }
  motionKey(): number { return Math.floor(this.s.elapsed * 10); }
  tick(dt:number):void {this.s.elapsed+=dt;}
  tap(i:number):void {
    const s=this.s;
    const value=s.cells[i];
    if(value<=s.steps)return;
    if(value!==s.steps+1){
      if(s.phase){s.elapsed+=2;s.tool++;}
      this.warn(!s.phase?'先找数字 1。':'顺序不对，加两秒。');return;
    }
    s.phase=1;
    s.steps++;
    this.effect='pop';
    s.score=Math.max(1,Math.round(25000/(8+s.elapsed)));
    if(s.steps===25)this.finish(true,'用时 '+s.elapsed.toFixed(1)+' 秒，含失误罚时。',s.score);
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((v:number,i:number)=>this.tile(i,5,v>s.steps?String(v):'',v<=s.steps?'tick':'',v<=s.steps?4:1));
  }
}
