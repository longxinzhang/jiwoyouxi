import { Play, around, series, clamp } from '../Play';

export class SeedSow extends Play {
  id: string = 'seedSow';
  help: string = '点下方一个种坑，把种子沿箭头逐坑分配。你的粮仓在右边，跳过对方粮仓。最后一粒进自己粮仓就再走一次，落在自己的空坑且对面有种子则一并收下。一排清空即收尾，多者胜。';
  setup():void {
    const n=3+this.rand(3);
    this.s.cells=[n,n,n,n,0,n,n,n,n,0];
    this.s.note='下排从左向右播，上排从右向左播。';
  }
  sum(from:number):number {return this.s.cells.slice(from,from+4).reduce((v:number,n:number)=>v+n,0);}
  status():string {return '你的粮仓 '+this.s.cells[4]+'    电脑 '+this.s.cells[9];}
  sow(i:number,home:number):boolean {
    const a=this.s.cells;
    let n=a[i];
    a[i]=0;
    while(n){
      i=(i+1)%10;
      if(i===13-home)continue;
      a[i]++;n--;
    }
    if(i>=home-4 && i<home && a[i]===1 && a[8-i]){
      a[home]+=a[8-i]+1;a[8-i]=0;a[i]=0;
    }
    this.s.selected=i;
    if(!this.sum(0)||!this.sum(5)){
      a[4]+=this.sum(0);a[9]+=this.sum(5);
      for(let k=0;k<10;k++)if(k!==4&&k!==9)a[k]=0;
      this.finish(a[4]>a[9],this.status(),a[4]*32);
      return false;
    }
    return i===home;
  }
  tap(i:number):void {
    const a=this.s.cells;
    if(i>3||!a[i]){this.warn('选下方还有种子的坑。');return;}
    this.move();
    if(this.sow(i,4)){this.s.note='正好落入粮仓，再走一次。';return;}
    while(!this.s.end){
      const opts=this.shuffled([5,6,7,8]).filter((k:number)=>a[k]>0);
      const extra=opts.find((k:number)=>k+a[k]===9);
      if(!this.sow(extra===undefined?opts[0]:extra,9))break;
    }
  }
  draw():void {
    this.part(-1,40,18,280,40,'电脑    ←    ←    ←','',0,17);
    this.part(-1,40,300,280,40,'你    →    →    →','',0,17);
    this.s.cells.forEach((v:number,i:number)=>{
      const home=i===4||i===9;
      const x=home?(i===9?9:297):65+(i<4?i:8-i)*58;
      const y=home?74:i<4?189:72;
      this.part(i<4?i:-1,x,y,54,home?210:98,String(v),'',i===this.s.selected?2:home?13:i<4?3:1,24);
      for(let j=0;j<Math.min(4,v);j++)this.part(-1,x+4+j*12,y+8,10,10,'','',8);
    });
  }
}
