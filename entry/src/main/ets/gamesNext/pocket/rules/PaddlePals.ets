import { Play, around, series, clamp } from '../Play';

export class PaddlePals extends Play {
  id: string = 'paddlePals';
  help: string = '你控制下方绿色球拍。拖动或点球台移动，先得五球获胜。击中球拍边缘可以打斜线，球会随回合加速。';
  realTime:boolean=true;
  gesture:boolean=true;
  period:number=32;
  setup():void {
    this.s.values=[180,180,180,170,110,186];
  }
  status():string{return '你  '+this.s.steps+'   比   '+this.s.tool+'  电脑';}
  buttons():string[]{return this.s.phase?['左移','右移']:['发球'];}
  drag(x:number,_y:number,_first:boolean):void {
    this.s.values[0]=clamp(x,49,311);
    this.s.phase=1;
  }
  tap(i:number):void {
    if(!this.s.phase){this.s.phase=1;return;}
    this.drag(this.s.values[0]+(i===-1?-45:45),0,true);
  }
  tick(dt:number):void {
    const s=this.s;
    const a=s.values;
    let remaining=dt;
    while(remaining>0 && !s.end){
      const step=Math.min(.012,remaining);remaining-=step;
      const speed=step*Math.min(215,107+s.level*7);
      a[1]=clamp(a[1]+clamp((a[5]<0?a[2]:180)-a[1],-speed,speed),47,313);
      a[2]+=a[4]*step;a[3]+=a[5]*step;
      if(a[2]<16||a[2]>344){a[4]*=-1;a[2]=clamp(a[2],16,344);}
      const bottom=a[5]>0;
      const offset=a[2]-(bottom?a[0]:a[1]);
      if((bottom?a[3]>=303:a[3]<=57)&&Math.abs(offset)<49){
        a[3]=bottom?303:57;
        a[4]=offset*5.4+(offset>=0?20:-20);
        a[5]=(bottom?-1:1)*Math.min(345,Math.abs(a[5])+20);
        this.effect='pop';
      }else if(a[3]>349||a[3]<11){
        if(bottom)s.tool++;
        else {s.steps++;s.score+=100;}
        if(s.steps===5||s.tool===5){this.finish(s.steps===5,this.status(),s.score);return;}
        a[2]=180;a[3]=180;a[4]=this.rand(2)?-120:120;a[5]=177;
        this.effect=bottom?'miss':'move';
      }
    }
  }
  draw():void {
    const a=this.s.values;
    this.part(-1,7,7,346,346,'','',12);
    this.part(-1,11,11,338,338,'','',3);
    for(let k=0;k<12;k++)this.part(-1,17+k*28,178,17,4,'','',15);
    this.part(-1,a[0]-43,312,86,16,'','',14);
    this.part(-1,a[1]-43,32,86,16,'','',6);
    this.part(-1,a[2]-11,a[3]-11,22,22,'','+ping');
  }
}
