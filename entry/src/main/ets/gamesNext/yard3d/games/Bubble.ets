import { Scene } from '../Scene';
import { Studio, length2, limit } from '../Studio';

// Cross-sections of an elevated trail, one control point every six metres.
const TRAILS:number[][]=[
  [0,0,1.5,2,1,0],
  [0,0,-2.7,-3,-1,2,2],
  [0,2,3,0,-3,-2,0],
  [0,0,-3,-2,1,4,1,0],
  [0,-2,0,3,0,-3,0,1],
  [0,2,1,-2,-4,-1,1,4,3],
  [0,-1,-3,0,3,0,-3,-2,0],
  [0,0,3,1,-2,-1,2,0,-3,0],
  [0,-2,1,4,1,2,-1,-4,-1,0],
  [0,1,4,1,-2,1,3,0,-3,0,2]
];
const WOODS:number[]=[0xF0BC78,0xC8855B,0x86B6B1,0xE19778,0xCAA0BC];
export class Bubble extends Studio {
  id:string='bubblePath';
  landscape:boolean=true;
  names:string[]=['风铃栈道','两棵松树','云朵弯','红球哨兵','落霞岛','冰面滑行','薄雾桥','斜风走廊','星星山口','天空环游'];
  help:string='左手推摇杆，或直接在画面上拖动。拉得越远滚得越快，松手后靠惯性滑行。也能点前进或后退持续滚动，推摇杆可接管方向，右手按刹停定住。收集金星，避开移动红球。蓝旗是存档点，掉落三次挑战结束。冰蓝色木板更滑。';
  private braking:boolean=false;
  private stickX:number=0;
  private stickZ:number=0;
  private get path():number[]{return TRAILS[this.stage];}
  private get extent():number{return (this.path.length-1)*6;}
  private get mid():number{return Math.floor((this.path.length-1)/2)*6;}
  private get ice():boolean{return this.stage===5||this.stage>7;}
  prepare():void {
    // x, distance, lateral/forward velocity, angle, lives, checkpoint, collected,
    // falling time, hit protection, cruise direction and horizontal nudge.
    this.s.state=[0,0,0,0,0,3,0,0,0,0,0,0];
    this.s.objects=new Array<number>(this.path.length-1).fill(0);
    this.s.note='左手推摇杆，右手刹停或自动前进。';
    this.cancel();
  }
  protected validSnapshot():boolean {
    const s=this.s,a=s.state;
    return s.selected===0&&s.phase<=2&&a[1]>=0&&a[1]<this.extent+1&&Number.isInteger(a[5])&&
      a[5]>=0&&a[5]<=3&&(a[6]===0||a[6]===this.mid)&&s.objects.every((n:number)=>n===0||n===1);
  }
  private center(d:number):number {
    const t=limit(d/6,0,this.path.length-1.000001);
    const i=Math.floor(t),f=t-i;
    return this.path[i]+(this.path[i+1]-this.path[i])*f;
  }
  private width(d:number):number {
    if(d<=1.5||Math.abs(d-this.mid)<1.4||d>this.extent-1.5)return 2.65;
    return 2.26-this.stage*.087+.18*Math.cos(d*.49);
  }
  private height(d:number):number {return .57*Math.sin(d*.24+this.stage)-.019*d;}
  private star(i:number):number {return this.center(i*6+3)+.55*Math.sin(this.stage+i*2.71);}
  private hasBumper(i:number):boolean {return this.stage>=3&&i%3===1&&i*6!==this.mid;}
  private bumper(i:number):number {return this.center(i*6)+Math.sin(this.s.elapsed*1.98+i)*1.28;}
  status():string {
    const a=this.s.state;
    return '机会 '+a[5]+'  ·  星 '+a[7]+'/'+this.s.objects.length+'  ·  '+Math.floor(a[1])+' m';
  }
  meter():number{return this.s.state[1]/this.extent;}
  labels():string[]{return ['左倾','前进','刹停','后退','右倾'];}
  action(i:number):void {
    const s=this.s,a=s.state;
    if(s.end||s.phase===2)return;
    this.stickX=0;this.stickZ=0;
    s.phase=1;
    if(i===2){
      a[2]=0;a[3]=0;a[10]=0;a[11]=0;s.note='已停稳，可以观察前面的机关。';return;
    }
    if(i===1||i===3)a[10]=i===1?1:-1;
    else if(i===0||i===4)a[11]=i===0?-1:1;
    s.note='刹停可以稳住球，蓝旗处自动记录。';
  }
  touch(_x:number,_y:number,dx:number,dy:number,e:number):void {
    const s=this.s;
    if(s.phase===2||s.end||this.braking)return;
    s.state[10]=0;s.state[11]=0;
    if(e===2){this.cancel();return;}
    if(length2(dx,dy)<.012){this.cancel();return;}
    s.phase=1;
    this.stickX=limit(dx*8,-1,1);this.stickZ=limit(-dy*5,-1,1);
  }
  press(i:number,down:boolean):void {
    if(i===2)this.braking=down;
    if(down)this.action(i);
  }
  steer(x:number,y:number):void {
    if(this.braking||this.s.end||this.s.phase===2)return;
    this.stickX=x;this.stickZ=-y;
    if(x!==0||y!==0){
      this.s.phase=1;
      this.s.state[10]=0;this.s.state[11]=0;
    }
  }
  cancel():void {this.braking=false;this.stickX=0;this.stickZ=0;}
  idle(dt:number):void {this.s.elapsed+=dt;}
  step(dt:number):void {
    const s=this.s,a=s.state;
    if(s.phase===2){
      a[8]+=dt;
      if(a[8]<.82)return;
      a[5]--;
      if(!a[5]){this.end(false,'掉下了木道，收集到 '+a[7]+' 颗星。',a[7]*55,false);return;}
      a[0]=this.center(a[6]);a[1]=a[6];a[8]=0;a[9]=.8;
      s.phase=0;s.note='已回到安全点，再次推动出发。';return;
    }
    if(this.braking)return;
    const grip=this.ice&&Math.sin(a[1]*.45)<0?2.55:5.2;
    const nudge=Math.sign(a[11]);
    a[11]=nudge*Math.max(0,Math.abs(a[11])-dt*3.3);
    a[2]+=((nudge*3.25+this.stickX*4.67)-a[2])*dt*grip;
    a[3]+=(this.stickZ*5.6+a[10]*3.42-a[3])*dt*grip;
    a[9]=Math.max(0,a[9]-dt);
    a[0]+=a[2]*dt;a[1]=Math.max(0,a[1]+a[3]*dt);
    a[4]+=a[3]*dt/.81;
    if(Math.abs(a[0]-this.center(a[1]))>this.width(a[1])+.06){
      this.cancel();s.phase=2;this.cue='splash';s.note='滑出木道了！';
      a[2]=a[3]=a[10]=a[11]=0;return;
    }
    if(a[1]>=this.mid&&a[6]===0){a[6]=this.mid;s.note='蓝旗已点亮，掉落后从这里出发。';this.cue='star';}
    const j=limit(Math.round(a[1]/6),0,s.objects.length-1);
    if(this.hasBumper(j)&&!a[9]&&length2(a[0]-this.bumper(j),a[1]-j*6)<1.12){
      a[2]=a[0]>this.bumper(j)?5.8:-5.8;a[3]=-3.2;a[9]=1.23;
      s.note='被弹开了！红球摆到另一侧再通过。';this.cue='bounce';
    }
    const i=Math.min(s.objects.length-1,Math.floor(a[1]/6));
    if(!s.objects[i]&&length2(a[0]-this.star(i),a[1]-6*i-3)<1){
      s.objects[i]=1;a[7]++;this.cue='star';s.note='金星 +1，收集更多星星可以加分。';
    }
    if(a[1]>=this.extent)this.end(true,'安全抵达，收集 '+a[7]+' 星，掉落 '+(3-a[5])+' 次。',350+a[7]*115+a[5]*120,a[5]===3);
  }
  draw(g:Scene):void {
    const s=this.s,a=s.state,z=a[1],x=a[0],h=this.height(z);
    const finish=this.extent;
    const back=g.aspect<1.21?6.5:5.47;
    g.camera(.74*x+.26*this.center(z),h+4.35,back-z,this.center(z+3.24),h+.08,-z-3.24,.95,0xACDAF1);
    for(let k=0;k<16;k++){
      const d=k*5-8;
      if(d<z-3||d>z+46)continue;
      const sign:number=k%2===0?1:-1;
      g.cloud(-sign*(7+Math.sin(k*7)*2)+.44*Math.sin(g.time+k),-3.76+Math.cos(k*2.2)*1.2,-d,1.54);
      if(k%3!==1){
        const b=sign*10.6+this.center(d);
        g.part(3,b,-5.3,-d,3.1,3.6,3.1,0x9E7E76,0,0,3.14);
        g.part(2,b,-1.58,-d,3.2,.29,3.2,0x90BC66);
        g.tree(b,-1.3,-d,1.65,k%3);
        g.tree(b-1.72,-1.3,-d-.44,1.12,(k+2)%3);
      }
    }
    for(let j=Math.max(-3,Math.floor((z-6)*2));j<=Math.min(finish*2+3,Math.ceil((z+35)*2));j++){
      const d=j*.5;
      const mid=this.center(d),y=this.height(d),w=this.width(d);
      const tin=this.ice&&Math.sin(d*.45)<0;
      const painted=Math.abs(d-this.mid)<1.4||d<1.5||d>finish-1.5;
      const color=painted?0x69B597:tin?0x9FD7E5:j%2===0?WOODS[this.stage%5]:WOODS[(this.stage+1)%5];
      g.box(mid,y-.134,-d,w,.134,.269,color,0,5);
      for(const sign of [-1,1]){
        g.box(mid+sign*(w-.113),y+.013,-d,.104,.033,.272,j%4<2?0xFFF0B0:0xE39944);
        if(j%4===0)g.part(2,mid+sign*(w-.37),y-1.65,-d,.145,1.45,.145,0x91664C,5);
      }
    }
    for(let i=0;i<s.objects.length;i++){
      const d=i*6+3;
      if(d<z-3||d>z+33)continue;
      if(!s.objects[i]){
        const px=this.star(i),y=this.height(d);
        g.shadow(px,y+.05,-d,.58);
        g.star(px,y+.93+.11*Math.sin(g.time*3+i),-d,.45);
      }
      if(this.hasBumper(i)){
        const bx=this.bumper(i),base=this.height(d-3);
        g.shadow(bx,base+.07,3-d,.65);
        g.ball(bx,base+.54,3-d,.47,0xE14F40);
        g.part(4,bx,base+.54,3-d,.53,.5,.53,0xFFF7C9);
      }
    }
    for(const side of [-1,1]){
      if(z<this.mid+1.3)g.flag(this.center(this.mid)+side*2.444,this.height(this.mid),-this.mid,
        1.18,a[6]?0x76DE79:0x4375CC);
      g.part(2,this.center(finish)+side*2.43,this.height(finish)+1.6,-finish,.125,1.6,.125,0xF5A742);
    }
    g.box(this.center(finish),this.height(finish)+3.2,-finish,2.73,.32,.165,0xD6574B);
    for(let i=-2;i<=2;i++)g.star(this.center(finish)+i*.89,this.height(finish)+3.2,.26-finish,.28);
    const y=h+.847-11*a[8]*a[8];
    if(!a[8])g.shadow(x,h+.055,-z,.92);
    const r=.815;
    g.bird(x,y-.665,-z,.54,Math.PI-.14*a[2],3,limit(a[2]*.29,-1,1),-.044*a[2]);
    g.part(11,x,y,-z,r,r,r,0);
    for(let i=0;i<6;i++){
      const angle=a[4]+i*Math.PI/3;
      g.ball(x+.55*Math.cos(angle),y+.579*Math.cos(angle),-z-.8*Math.sin(angle),.044,0xE0FCF9);
    }
  }
}
