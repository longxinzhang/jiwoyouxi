import { Play, around, series, clamp } from '../Play';

export class SunWheel extends Play {
  id: string = 'sunWheel';
  help: string = '点开始让风轮转动。点画面从下方插入旗子，和已有旗子的夹角要大于 18 度。插好八面即可，碰到旧旗会少一次机会。';
  realTime:boolean=true;
  period:number=35;
  setup():void {
    this.s.path=[0,145+this.rand(70)];this.s.tool=3;this.s.values=[0];
    this.s.note='对准下方箭头，等空档转到这里。';
  }
  status():string{return '已插 '+this.s.steps+' / 8    机会 '+this.s.tool;}
  buttons():string[]{return [this.s.phase?'插旗':'开始转动'];}
  mastered():boolean{return this.s.tool>=2;}
  tick(dt:number):void {
    const s=this.s;
    s.values[0]=(s.values[0]+dt*(54+3*s.steps+Math.min(35,2*s.level)))%360;
  }
  free(angle:number):boolean {
    return this.s.path.every((p:number)=>Math.abs((p-angle+540)%360-180)>18);
  }
  tap(_i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;return;}
    const target=(450-s.values[0])%360;
    if(!this.free(target)){
      s.tool--;
      this.warn('撞旗了，等下一个空档。');
      if(!s.tool)this.finish(false,'风轮上多了 '+s.steps+' 面旗。',s.score);
      return;
    }
    this.move();s.path.push(target);s.score+=100;
    if(s.steps>=8)this.finish(true,'彩旗都迎风飘起来啦！',s.score+s.tool*50);
  }
  draw():void {
    const s=this.s;
    this.part(0,0,0,360,360);
    this.part(-1,77,58,206,206,'','+wheel',0,20,s.values[0]);
    s.path.forEach((v:number,k:number)=>{
      const t=v+s.values[0];
      this.part(-1,155+Math.cos(t*Math.PI/180)*119,136+Math.sin(t*Math.PI/180)*119,50,50,
        '',k<2?'+pinDark':'+pin',0,20,t+90);
    });
    this.part(-1,139,120,82,82,'','chick');
    this.part(-1,150,302,60,52,'↑','',2,34);
  }
}
