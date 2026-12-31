import { Scene } from '../Scene';
import { Studio, limit, length2 } from '../Studio';

class Hole {
  name:string; x:number; z:number; wind:number; blocks:number[]; pools:number[];
  constructor(name:string, x:number,z:number,blocks:number[]=[],pools:number[]=[],wind:number=0) {
    this.name=name;this.x=x;this.z=z;this.blocks=blocks;this.pools=pools;this.wind=wind;
  }
}
// Obstacle [x,z,half width,half depth,travel] and water [x,z,radius].
const COURSES:Hole[]=[
  new Hole('第一缕阳光',0,-4),
  new Hole('杏子弯道',1.68,-3.9,[-1,.34,1.48,.21,0]),
  new Hole('池边散步',-1.5,-4,[1,-1,1.4,.18,0],[.75,1.42,.91]),
  new Hole('移动木门',0,-4.1,[0,-.4,.74,.24,1.68]),
  new Hole('左右相逢',1.52,-4.21,[-1.5,1.65,1.33,.22,0,1.38,-1.14,1.57,.24,0]),
  new Hole('薄荷海风',-1.58,-3.92,[.88,-.4,.33,1.29,0],[-1.94,1,.54],.45),
  new Hole('浮桥小径',0,-4.12,[0,-2.26,.66,.19,1.52],[-1.7,.41,1.02,1.7,.41,1.02]),
  new Hole('橘子回廊',1.73,-4.12,[-.49,1.44,.28,.8,0,1.14,-1.16,.29,1.3,0],[-2,-.87,.74],-.38),
  new Hole('落日风车',-1.65,-4.23,[0,1.27,.66,.19,1.72,.58,-1.66,1.44,.17,0],[1.98,3,.48],.29)
];

export class Golf extends Studio {
  id:string='chickGolf';
  help:string='左右滑动调方向，向下拉杆后松手击球。也能用下方按键微调角度与力度，再点挥杆。虚线表示出球方向。借木边反弹，避开水池和移动挡板。球要慢下来才能入洞。每洞最多八杆。';
  names:string[]=COURSES.map((v:Hole)=>v.name);
  private angle:number=0;
  private power:number=0;
  private dragging:boolean=false;
  private get course():Hole{return COURSES[this.stage];}

  prepare():void {
    this.s.state=[0,4,0,0,0,.75,0,4,0];
    this.s.note=this.course.wind?'风会吹向'+(this.course.wind>0?'右边':'左边')+'，预留一些角度。':'左右调方向，下拉松手击球。';
    this.aim();
    if(this.stage>0)this.s.state[5]=.62;
  }
  protected validSnapshot():boolean {
    const s=this.s;
    return s.selected===0&&s.phase<=1&&s.moves<=8&&s.state[5]>=0&&s.state[5]<=1;
  }
  private aim():void {
    const a=this.s.state;
    a[4]=Math.atan2(this.course.x-a[0],a[1]-this.course.z);
    const distance=length2(this.course.x-a[0],this.course.z-a[1]);
    a[5]=limit((Math.sqrt(4.9*distance+1.8)-2)/6,.025,1);
  }
  idle(dt:number):void {if(this.course.blocks.length)this.s.elapsed+=dt;}
  status():string {
    const a=this.s.state;
    return '第 '+Math.min(this.s.moves+(this.s.phase||this.s.end?0:1),8)+' 杆  ·  力度 '+Math.round(a[5]*100)+'%';
  }
  labels():string[]{return ['左转','减力',this.s.phase?'滚动中':'挥杆','加力','右转'];}
  action(i:number):void {
    if(this.s.end||this.s.phase)return;
    const a=this.s.state;
    if(i===0||i===4)a[4]+=i===0?-.085:.085;
    if(i===1||i===3)a[5]=limit(a[5]+(i===1?-.05:.05),.01,1);
    if(i===2)this.hit();
  }
  touch(_x:number,_y:number,dx:number,dy:number,event:number):void {
    const a=this.s.state;
    if(this.s.phase||this.s.end)return;
    if(event===0){this.angle=a[4];this.power=a[5];this.dragging=true;}
    if(!this.dragging)return;
    a[4]=this.angle+dx*3.9;
    a[5]=dy>.065?limit((dy-.05)*2.6,.01,1):this.power;
    if(event===2){
      this.dragging=false;
      if(dy>.105)this.hit();
    }
  }
  cancel():void {this.dragging=false;}
  private hit():void {
    const s=this.s,a=s.state;
    a[6]=a[0];a[7]=a[1];a[8]=0;
    const speed=2+6*a[5];
    a[2]=Math.sin(a[4])*speed;a[3]=-Math.cos(a[4])*speed;
    s.phase=1;s.moves++;s.note='';this.cue='hit';
  }
  private wood(a:number[],i:number,time:number):void {
    const b=this.course.blocks;
    const x=b[i]+b[i+4]*Math.sin(time*1.57);
    const dx=a[0]-x,dz=a[1]-b[i+1];
    const ox=b[i+2]+.128-Math.abs(dx),oz=b[i+3]+.128-Math.abs(dz);
    if(ox<=0||oz<=0)return;
    if(ox<oz){a[0]+=Math.sign(dx||1)*ox;a[2]=-a[2]*.76+b[i+4]*Math.cos(time*1.57)*.55;}
    else {a[1]+=Math.sign(dz||1)*oz;a[3]=-a[3]*.74;}
    this.cue='bounce';
  }
  private rest(note:string):void {
    this.s.phase=0;this.s.note=note;
    if(this.s.moves>=8)this.end(false,'用完了八杆，再试试沿边反弹。',0,false);
    else this.aim();
  }
  step(dt:number):void {
    const s=this.s,a=s.state,c=this.course;
    a[8]+=dt;
    if(a[8]<.17)return;
    const speed=length2(a[2],a[3]);
    const k=Math.max(0,1-2.45*dt/Math.max(speed,.001));
    a[2]=(a[2]+c.wind*dt)*k;a[3]*=k;
    a[0]+=a[2]*dt;a[1]+=a[3]*dt;
    for(let j=0;j<2;j++){
      const edge=j===0?2.84:4.82;
      if(Math.abs(a[j])>edge){
        a[j]=Math.sign(a[j])*edge;
        a[j+2]*=-.78;this.cue='bounce';
      }
    }
    for(let i=0;i<c.blocks.length;i+=5)this.wood(a,i,s.elapsed);
    for(let i=0;i<c.pools.length;i+=3){
      if(length2(a[0]-c.pools[i],a[1]-c.pools[i+1])<c.pools[i+2]){
        a[0]=a[6];a[1]=a[7];this.cue='splash';this.rest('落水了，球回到挥杆前。');return;
      }
    }
    if(length2(c.x-a[0],c.z-a[1])<.285 && speed<2.68){
      a[0]=c.x;a[1]=c.z;
      this.end(true,s.moves===1?'一杆入洞！':'小球落袋，完成第 '+s.moves+' 杆。',1250-s.moves*100,s.moves<=3);return;
    }
    if(speed<.05||a[8]>6)this.rest('球停下了，可以重新瞄准。');
  }

  draw(g:Scene):void {
    const s=this.s,a=s.state,c=this.course;
    const t=g.time;
    const winter=this.stage%3===2;
    if(g.aspect>1.23){
      g.camera(10.7,13.8,0,0,0,0,-Math.max(6.08,11.4/g.aspect),0xC1E6ED);
    }else{
      g.camera(0,13.8,g.aspect<.7?8.65:10.7,0,0,.02,-Math.max(9.34,7.56/g.aspect),0xC1E6ED);
    }
    g.box(0,-.68,0,35,.16,35,winter?0x57ACBD:0x73BEBE,0,15);
    for(let k=0;k<16;k++){
      const x=Math.cos(k*2.7)*3.24;
      const z=(k%2?1:-1)*(6.11+.52*(k%4));
      const r=.233+.09*Math.cos(k*2.24);
      g.part(2,x,-.468,z,r,.028,r,0x4EAA79);
      if(k%3===0){
        for(let j=0;j<5;j++)g.ball(x+.091*Math.cos(j*1.257),-.397,z+.091*Math.sin(j*1.257),.074,0xFFF2E6);
        g.ball(x,-.354,z,.063,0xF8CB62);
      }
    }
    g.box(0,-.33,0,3.48,.325,5.45,0xBE874E,0,5);
    g.box(0,-.07,0,3.27,.07,5.28,winter?0x74BF9C:0x9AD469,0,4);
    for(const f of [-1,1]){
      g.box(f*3.11,.09,0,.145,.15,5.12,0xFFE097,0,5);
      g.box(0,.09,f*5.09,3.22,.15,.14,0xFADA93,0,5);
      for(let k=0;k<6;k++){
        const z=k*2.3-5.5;
        const x=f*(4.52+.32*Math.sin(k*5+this.stage)+(g.aspect>1.23&&f>0?.58:0));
        g.part(2,x,-.36,z,1.23,.27,1.2,0x6C9D56);
        g.tree(x,-.08,z,(g.aspect>1.23&&f>0?.59:.82)+.146*Math.cos(k*3.3), (k+this.stage)%3);
      }
    }
    for(let i=0;i<c.pools.length;i+=3){
      const x=c.pools[i],z=c.pools[i+1],r=c.pools[i+2];
      g.part(2,x,.004,z,r+.067,.017,r+.067,0xE4C774);
      g.part(2,x,.026,z,r,.012,r,0x3DA9CC);
      g.part(4,x,.045,z,r*.64,.1,r*.64,0x95E5E2);
    }
    for(let i=0;i<c.blocks.length;i+=5){
      const b=c.blocks,x=b[i]+b[i+4]*Math.sin(s.elapsed*1.57);
      g.shadow(x,.006,b[i+1],b[i+2]+.33,b[i+3]+.31);
      g.box(x,.215,b[i+1],b[i+2],.215,b[i+3],b[i+4]?0xDF6A48:0xB97448,0,5);
      for(const f of [-1,1])g.ball(x+f*b[i+2]*.7,.45,b[i+1],.055,0xFFE69B);
    }
    g.part(2,c.x,.021,c.z,.34,.021,.34,0xFFF7E1);
    g.part(2,c.x,.039,c.z,.272,.015,.272,0x223B37);
    g.flag(c.x,.032,c.z,1.08,0xDC4E42,g.aspect>1.23);
    const x=s.phase?a[6]:a[0],z=s.phase?a[7]:a[1];
    const side=x>1?1:-1;
    const bx=x+.63*side,bz=z+.055;
    const motion=s.phase?Math.sin(Math.min(1,a[8]*2.95)*Math.PI*2):.05*Math.sin(t*2);
    g.shadow(bx,.005,bz,.57);
    g.bird(bx,.024,bz,.74,side<0?1.49:-1.49,s.end===1?6:1,side*motion);
    g.shadow(a[0],.008,a[1],.24);
    g.ball(a[0],.163,a[1],.147,0xFFFDF1);
    if(!s.phase&&!s.end){
      const radius=1+.93*a[5];
      for(let j=0;j<9;j++){
        const offset=.25+j*radius/8;
        const px=x+Math.sin(a[4])*offset,pz=z-Math.cos(a[4])*offset;
        if(Math.abs(px)>2.97||Math.abs(pz)>4.98)break;
        g.ball(px,.09,pz,.058,j===8?0xD96431:0xFFFDE3);
      }
      g.part(4,x,.054,z,.25,.06,.25,0xDA8E24);
    }
  }
}
