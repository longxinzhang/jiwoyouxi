import { Play, around, series, clamp } from '../Play';

export class MeteorGuard extends Play {
  id: string = 'meteorGuard';
  help: string = '点天空，水珠就从岛心射向那里并炸开水花。瞄准火种前方一点。可连续发射三颗，漏过三团火种则守岛失败。灭掉 10 团即可。';
  realTime:boolean=true;
  scene:string='1';
  period:number=35;
  gesture:boolean=true;
  setup():void {this.s.cells=[70+this.rand(210),44,55];this.s.tool=3;this.s.values=[1.3];}
  buttons():string[]{return this.s.phase?[]:['开始守岛'];}
  status():string{return '扑灭 '+this.s.steps+' / 10    岛屿耐久 '+this.s.tool;}
  mastered():boolean{return this.s.tool>=2;}
  tap(_i:number):void {this.s.phase=1;}
  drag(x:number,y:number,first:boolean):void {
    const s=this.s;
    if(!first||s.path.length>=12)return;
    s.phase=1;s.path.push(180,314,clamp(x,14,346),clamp(y,14,282));this.effect='tap';
  }
  tick(dt:number):void {
    const s=this.s;
    const f=s.cells,b=s.path;
    s.values[0]-=dt;
    if(s.values[0]<=0){f.push(26+this.rand(309),0,50+this.rand(28)+Math.min(25,s.level*2));s.values[0]=1.55-this.rand(35)*.01;}
    for(let i=f.length-3;i>=0;i-=3){
      f[i+1]+=dt*f[i+2];
      if(f[i+1]>=305){f.splice(i,3);s.tool--;this.effect='miss';}
    }
    for(let k=b.length-4;k>=0;k-=4){
      const dx=b[k+2]-b[k],dy=b[k+3]-b[k+1];
      const length=Math.sqrt(dx*dx+dy*dy);
      const t=length===0?1:Math.min(1,dt*565/length);
      b[k]+=dx*t;b[k+1]+=dy*t;
      if(t===1){
        s.deck=[b[k],b[k+1],.24];
        for(let j=f.length-3;j>=0;j-=3){
          if(Math.pow(f[j]-b[k],2)+Math.pow(f[j+1]-b[k+1],2)<=44*44){
            f.splice(j,3);s.steps++;s.score+=100;this.effect='pop';
          }
        }
        b.splice(k,4);
      }
    }
    if(s.deck.length){s.deck[2]-=dt;if(s.deck[2]<=0)s.deck=[];}
    if(s.tool<=0||s.steps>=10)this.finish(s.tool>0,'拦下了 '+s.steps+' 团火种。',s.score);
  }
  draw():void {
    const s=this.s;
    this.part(-1,99,305,162,52,'','leaf');
    this.part(-1,152,282,56,56,'','window');
    for(let i=0;i<s.cells.length;i+=3)this.part(-1,s.cells[i]-23,s.cells[i+1]-23,46,46,'','+flame');
    for(let k=0;k<s.path.length;k+=4)this.part(-1,s.path[k]-10,s.path[k+1]-10,20,20,'','+rain');
    if(s.deck.length)this.part(-1,s.deck[0]-44,s.deck[1]-44,88,88,'','+splash');
  }
}
