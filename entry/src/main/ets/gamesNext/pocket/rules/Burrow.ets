import { Play, around, series, clamp } from '../Play';

export class Burrow extends Play {
  id: string = 'burrow';
  help: string = '点开始后，地鼠和兔子会同时冒头。只点棕色地鼠，白兔不能碰。十八轮里抓到十二只就赢，点空或点错都会错过这一轮。';
  realTime:boolean=true;
  scene:string='0';
  period:number=100;
  setup():void {this.s.values=[1,7];}
  freshPair():void {
    const s=this.s;
    const options=this.shuffled(series(9).filter((i:number)=>i!==s.values[0]));
    s.values=options.slice(0,2);s.elapsed=0;
    if(s.steps>=12||s.tool>=18)this.finish(s.steps>=12,'这次抓住了 '+s.steps+' 只地鼠。',s.score);
  }
  buttons():string[]{return this.s.phase?[]:['开始守菜'];}
  status():string{return '抓到 '+this.s.steps+' / 12    剩余 '+(18-this.s.tool)+' 轮';}
  tap(i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;return;}
    if(i===s.values[0]){s.steps++;s.score+=Math.max(50,130-Math.floor(s.elapsed*50));this.effect='pop';}
    else this.warn(i===s.values[1]?'兔子是来帮忙的。':'这里已经空了。');
    s.tool++;this.freshPair();
  }
  motionKey(): number { return this.s.tool; }
  tick(dt:number):void {
    this.s.elapsed+=dt;
    if(this.s.elapsed>=Math.max(.65,1.58-this.s.level*.04-this.s.tool*.035)){
      this.s.tool++;this.s.note='地鼠溜走了。';this.freshPair();
    }
  }
  draw():void {
    for(let i=0;i<9;i++){
      const x=14+i%3*113;
      const y=41+Math.floor(i/3)*102;
      this.part(i,x,y,105,100);
      this.part(-1,x+8,y+53,90,38,'','',13);
      if(this.s.values.includes(i))this.part(-1,x+5,y,94,93,'',i===this.s.values[0]?'+mole':'+rabbit');
    }
  }
}
