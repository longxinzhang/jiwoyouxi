import { Play, around, series, clamp } from '../Play';

export class ArcheryBay extends Play {
  id: string = 'archeryBay';
  help: string = '先点开始，力度条会往返移动，再点出手。篮筐越远，需要的力度越大。球下降时穿过篮筐才算进，八投命中五次过关。';
  realTime:boolean=true;
  scene:string='1';
  period:number=32;
  setup():void { this.s.values=[0,1,40,263,0,195+this.rand(120)]; }
  buttons():string[]{return [this.s.phase===2?'飞行中':this.s.phase?'出手':'开始'];}
  status():string{return '命中 '+this.s.steps+' / 5    剩余 '+(8-this.s.tool)+' 球';}
  tap(_i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;return;}
    if(s.phase!==1)return;
    s.phase=2;s.elapsed=0;
    s.values[4]=115+s.values[0]*170;
    this.effect='move';
  }
  tick(dt:number):void {
    const s=this.s;
    const a=s.values;
    if(s.phase===1){
      const p=a[0]+dt*(.68+Math.min(s.level*.04,.46))*a[1];
      if(p>=1||p<=0)a[1]*=-1;
      a[0]=clamp(p,0,1);return;
    }
    const old=a[3];
    s.elapsed+=dt;
    a[2]=40+s.elapsed*a[4];a[3]=263-400*s.elapsed+315*s.elapsed*s.elapsed;
    if(old<186&&a[3]>=186){
      const at=a[2]-dt*a[4]*(a[3]-186)/(a[3]-old);
      if(Math.abs(at-a[5])<=23){
        s.steps++;s.score+=100;this.effect='pop';s.note='空心入筐！';
      }else this.warn(at<a[5]?'差一点，再用力些。':'投远了，下次轻一点。');
      s.tool++;
    }
    if(a[3]>300){
      if(s.steps>=5 || s.tool>=8){this.finish(s.steps>=5,'这场命中 '+s.steps+' 球。',s.score);return;}
      a[2]=40;a[3]=263;a[5]=195+this.rand(120);s.phase=1;
    }
  }
  draw():void {
    const a=this.s.values;
    this.part(0,0,0,360,360);
    this.part(-1,18,275,55,22,'','',13);
    this.part(-1,a[5]-37,179,74,46,'','+hoop');
    this.part(-1,a[2]-16,a[3]-16,32,32,'','+basketball');
    this.part(-1,23,316,314,18,'','',1);
    this.part(-1,25,318,Math.max(1,a[0]*310),14,'','',8);
    this.part(-1,20+a[0]*310,310,10,30,'','',14);
  }
}
