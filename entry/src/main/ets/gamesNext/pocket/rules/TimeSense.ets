import { Play, around, series, clamp } from '../Play';

export class TimeSense extends Play {
  id: string = 'timeSense';
  help: string = '点开始，第一秒过后计数会藏起来。凭感觉在目标秒数按停，误差不超过 0.65 秒就算准时。五次里准时三次获胜，超过目标两秒自动停止。';
  realTime:boolean=true;
  period:number=25;
  setup():void {this.s.deck=this.shuffled([20,25,30,35,40]);}
  status():string{return '准时 '+this.s.steps+' / 3    机会 '+(5-this.s.tool);}
  buttons():string[]{return [this.s.phase?'停表':'开始计时'];}
  mastered():boolean{return this.s.values.some((v:number)=>v<=30);}
  motionKey():number{return this.s.elapsed<1?Math.floor(this.s.elapsed*20):21;}
  done():void {
    const s=this.s,target=s.deck[s.tool]/10;
    const diff=Math.round((s.elapsed-target)*100);
    const error=Math.abs(diff);
    s.values.push(error);s.phase=0;s.tool++;
    s.note='目标 '+target+' 秒，实际 '+s.elapsed.toFixed(2)+' 秒，'+(diff<0?'快':'慢')+(error/100).toFixed(2)+' 秒。';
    if(error<=65){s.steps++;s.score+=200-error*2;this.effect='pop';}
    else this.effect='miss';
    if(s.steps>=3||s.tool>=5)this.finish(s.steps>=3,s.note+' 最小误差 '+(Math.min(...s.values)/100).toFixed(2)+' 秒。',s.score);
  }
  tap(_i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;s.elapsed=0;s.note='数字消失后，在心里数。';}
    else this.done();
  }
  tick(dt:number):void {
    const s=this.s;s.elapsed+=dt;
    if(s.elapsed>=s.deck[s.tool]/10+2)this.done();
  }
  draw():void {
    const s=this.s;
    const target=s.deck[Math.min(4,s.tool)]/10;
    this.part(0,10,12,340,330,'','',1);
    this.part(-1,55,26,250,43,'目标  '+target.toFixed(1)+' 秒','',3,22);
    this.part(-1,73,77,214,190,'','+watch');
    this.part(-1,121,156,118,44,s.phase?s.elapsed>=1?'···':s.elapsed.toFixed(1):'0.0','',15,32);
    for(let i=0;i<5;i++)this.part(-1,28+62*i,284,56,40,s.values[i]===undefined?'·':(s.values[i]/100).toFixed(2),
      '',s.values[i]===undefined?4:s.values[i]<=65?3:5,15);
  }
}
