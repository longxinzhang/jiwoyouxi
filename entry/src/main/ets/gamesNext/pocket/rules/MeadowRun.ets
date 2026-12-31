import { Play, around, series, clamp } from '../Play';

export class MeadowRun extends Play {
  id: string = 'meadowRun';
  help: string = '点开始让小鸡起跑。石头接近时点画面起跳，落地后才能再跳。连过十二块石头到达山顶。';
  realTime: boolean=true;
  scene: string='0';
  period: number=32;
  setup():void {this.s.values=[0,0,322,34];}
  buttons():string[]{return [this.s.phase?'跳跃':'起跑'];}
  status():string{return '越过石头 '+this.s.steps+' / 12';}
  tap(_i:number):void {
    if(!this.s.phase){this.s.phase=1;return;}
    if(this.s.values[0]<=0){this.s.values[1]=447;this.effect='pop';}
  }
  tick(dt:number):void {
    const s=this.s;
    const a=s.values;
    a[1]-=930*dt;
    a[0]=Math.max(0,a[0]+a[1]*dt);
    if(!a[0])a[1]=0;
    a[2]-=(139+s.steps*8+Math.min(40,s.level*4))*dt;
    if(a[2]<98 && a[2]+a[3]>63 && a[0]<a[3]*.66){
      this.finish(false,'碰到石头了，已连续越过 '+s.steps+' 块。',s.score);return;
    }
    if(a[2]+a[3]<0){
      s.steps++;
      s.score+=100;
      a[2]=364+this.rand(105);
      a[3]=28+this.rand(20);
      this.effect='move';
      if(s.steps>=12)this.finish(true,'一路越过十二块石头。',s.score);
    }
  }
  draw():void {
    const a=this.s.values;
    this.part(0,0,0,360,360);
    this.part(-1,0,280,360,7,'','',12);
    this.part(-1,49,227-a[0],60,60,'','chick',0,20,-a[1]/26);
    this.part(-1,a[2],282-a[3],a[3],a[3],'','pebble');
    for(let i=0;i<12;i++)this.part(-1,28+i*25,307,20,20,'',i<this.s.steps?'star':'',i<this.s.steps?0:4);
  }
}
