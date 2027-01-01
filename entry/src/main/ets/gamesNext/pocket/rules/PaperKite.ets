import { Play, around, series, clamp } from '../Play';

export class PaperKite extends Play {
  id: string = 'paperKite';
  help: string = '拖动纸鸢避开落雨，或点空位移过去。坚持 15 秒即可。碰到雨团后有短暂无敌时间，风筝变小时可以调整方向。';
  realTime:boolean=true;
  gesture:boolean=true;
  scene:string='1';
  period:number=35;
  setup():void {
    const s=this.s;s.tool=3;s.values=[180,259,0];
    for(let i=0;i<5;i++)s.cells.push(24+this.rand(312),-100*i,80+this.rand(55));
  }
  buttons():string[]{return this.s.phase?['向左','向右']:['放风筝'];}
  status():string {return '还有 '+Math.ceil(15-this.s.elapsed)+' 秒    机会 '+this.s.tool;}
  mastered():boolean{return this.s.tool>=2;}
  tap(i:number):void {
    const s=this.s;
    if(!s.phase)s.phase=1;
    else this.drag(s.values[0]+(i===-1?-55:55),s.values[1],true);
  }
  drag(x:number,y:number,_first:boolean):void {
    this.s.phase=1;
    this.s.values[0]=clamp(x,26,334);this.s.values[1]=clamp(y,60,298);
  }
  tick(dt:number):void {
    const s=this.s;s.elapsed=Math.min(15,s.elapsed+dt);
    const a=s.cells;
    s.values[2]=Math.max(0,s.values[2]-dt);
    for(let i=0;i<a.length;i+=3){
      a[i+1]+=dt*(a[i+2]+s.elapsed*3+Math.min(35,s.level*2));
      if(a[i+1]>385){a[i]=24+this.rand(312);a[i+1]=-24-this.rand(70);}
      const dx=a[i]-s.values[0],dy=a[i+1]-s.values[1];
      if(!s.values[2]&&dx*dx+dy*dy<780){
        s.tool--;s.values[2]=1.45;a[i+1]=-50;this.effect='miss';
      }
    }
    s.score=Math.floor(s.elapsed*70);
    if(!s.tool||s.elapsed>=15)this.finish(s.tool>0,'飞行了 '+s.elapsed.toFixed(1)+' 秒。',s.score+s.tool*90);
  }
  draw():void {
    const s=this.s;
    for(let i=0;i<s.cells.length;i+=3)this.part(-1,s.cells[i]-17,s.cells[i+1]-17,34,34,'','+rain');
    const w=s.values[2]>0?36:58;
    this.part(-1,s.values[0]-w/2,s.values[1]-w*.38,w,w,'','+kite');
    this.part(-1,9,337,Math.max(1,342*(1-s.elapsed/15)),9,'','',8);
  }
}
