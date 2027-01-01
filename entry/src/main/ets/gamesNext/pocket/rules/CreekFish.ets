import { Play, around, series, clamp } from '../Play';

export class CreekFish extends Play {
  id: string = 'creekFish';
  help: string = '抛竿后，等浮漂下沉、出现咬钩提示再提竿。接着点四次收线，留心张力条，变红先等一等。跑掉三条就结束，钓起三条即胜。';
  realTime:boolean=true;
  period:number=60;
  scene:string='1';
  setup():void {this.s.values=[0,0,0];this.s.tool=3;}
  buttons():string[]{return [[ '抛竿','等待中','提竿！','收线' ][this.s.phase]];}
  status():string{return '收获 '+this.s.steps+' / 3    机会 '+this.s.tool;}
  mastered():boolean{return this.s.tool>=2;}
  release(reason:string):void {
    const s=this.s;
    s.tool--;s.phase=0;s.values=[0,0,0];this.warn(reason);
    if(!s.tool)this.finish(false,'鱼儿游走了，先等等浮漂。',s.score);
  }
  tap(_i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;s.values=[1+this.rand(23)*.1,0,0];s.note='等浮漂沉入水中。';return;}
    if(s.phase===1){this.release('提早了，再等等。');return;}
    if(s.phase===2){s.phase=3;s.note='留心张力，点收线。';return;}
    const v=s.values;
    if(v[1]>66){this.release('用力太猛，鱼线断了。');return;}
    v[1]+=34;v[2]++;
    s.note=v[1]>66?'先等张力降下来。':'还要收线 '+(4-v[2])+' 次。';
    if(v[2]>=4){
      s.steps++;s.phase=0;s.score+=200;this.effect='pop';s.note='钓上来啦，再抛一竿吧。';
      if(s.steps>=3)this.finish(true,'带着三条鱼回家。',s.score+s.tool*60);
    }
  }
  tick(dt:number):void {
    const s=this.s;
    if(s.phase===3){s.values[1]=Math.max(0,s.values[1]-dt*46);return;}
    s.values[0]-=dt;
    if(s.values[0]>0)return;
    if(s.phase===1){s.phase=2;s.values[0]=1.95;s.note='咬钩了，快提竿！';this.effect='pop';}
    else this.release('鱼儿跑掉了。');
  }
  motionKey():number {
    return this.s.phase===3?Math.round(this.s.values[1])+10:this.s.phase;
  }
  draw():void {
    const s=this.s;
    this.part(0,0,0,360,360);
    this.part(-1,52,28,256,40,['轻点抛竿','安静等待','咬钩了！','收线 '+s.values[2]+' / 4'][s.phase],'',s.phase===2?2:1,18);
    this.part(-1,138,s.phase===2?160:87,84,90,'','+float');
    this.part(-1,123,191,114,47,'','wave');
    this.part(-1,s.phase===3?130:62,s.phase===3?235-s.values[2]*21:225,85,76,'','fish_right');
    this.part(-1,30,306,300,34,'','',1);
    if(s.phase===3)this.part(-1,32,309,Math.max(1,s.values[1]*2.96),28,'','',s.values[1]>66?6:9);
  }
}
