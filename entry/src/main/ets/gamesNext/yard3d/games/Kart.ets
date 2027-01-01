import { Scene } from '../Scene';
import { Studio, limit, length2 } from '../Studio';

class Sample {
  x:number=0; z:number=0; dx:number=0; dz:number=-1;
  distance:number=0;
  get yaw():number {return Math.atan2(this.dx,this.dz);}
  constructor(x:number=0,z:number=0){this.x=x;this.z=z;}
}

// Distance along the loop and lateral offset use metres. Rendering, AI and
// player physics all interpolate the same arc-length table, including the seam.
class Circuit {
  nodes:Sample[]=[];
  length:number=0;
  constructor(k:number){
    const count=104;
    for(let i=0;i<count;i++){
      const t=2*Math.PI*i/count;
      const r=23+[0,3,2.7,3.1,2.5,3.6][k]*Math.sin(t*[0,2,3,3,4,3][k]+k*.79);
      const x=r*Math.cos(t)+[0,1,1,-2.7,1.6,-2][k]*Math.sin(2*t);
      const z=-r*Math.sin(t)*(1.18+.09*(k%3))+[0,0,-2,1,-1.8,3][k]*Math.cos(2*t);
      this.nodes.push(new Sample(x,z));
    }
    for(let i=0;i<count;i++){
      const p=this.nodes[i],q=this.nodes[(i+1)%count],b=this.nodes[(i+count-1)%count];
      const len=length2(q.x-b.x,q.z-b.z);
      p.dx=(q.x-b.x)/len;p.dz=(q.z-b.z)/len;
      p.distance=this.length;
      this.length+=length2(q.x-p.x,q.z-p.z);
    }
  }
  sample(m:number,lateral:number):Sample {
    const d=(m%this.length+this.length)%this.length;
    let lo=0,hi=this.nodes.length;
    while(hi-lo>1){
      const mid=(lo+hi)>>1;
      if(this.nodes[mid].distance<=d)lo=mid;
      else hi=mid;
    }
    const a=this.nodes[lo],b=this.nodes[hi%this.nodes.length];
    const k=(d-a.distance)/((hi<this.nodes.length?b.distance:this.length)-a.distance);
    const p=new Sample();
    p.dx=a.dx+(b.dx-a.dx)*k;p.dz=a.dz+(b.dz-a.dz)*k;
    p.x=a.x+(b.x-a.x)*k-p.dz*lateral;p.z=a.z+(b.z-a.z)*k+p.dx*lateral;
    return p;
  }
  bend(d:number):number {
    const a=this.sample(d,0),b=this.sample(d+6,0);
    return a.dx*b.dz-a.dz*b.dx;
  }
}

const FIELDS:number[]=[0x8BC575,0xF8C273,0x79BCB2,0xDC9879,0xA4CDE2,0x9391B5];
const LANE:number[]=[-2.1,0,2.1];
export class Kart extends Studio {
  id:string='cushionKart';
  landscape:boolean=true;
  names:string[]=['梨花牧场','金色麦浪','海风环岛','枫谷急弯','雪松湖','紫霞山道'];
  help:string='点发车后自动前进。左手点箭头换一道，按住可连续换道，右手漂移、冲刺或按住刹车。也能直接横划赛道，避开锥桶和别的车。黄闪电补能，满 35 可冲刺。弯道点漂移可攒能，直路漂移会损失速度。冲刺还能撞开锥桶。跑完两圈，争取前三名。';
  private route:Circuit=new Circuit(0);
  private direction:number=-1;
  private held:number=0;
  private braking:boolean=false;
  private gesture:boolean=false;
  private anchor:number=0;
  private get count():number {return 12+this.stage;}
  prepare():void {
    this.route=new Circuit(this.stage);
    // metres, speed, lateral, energy, boost, slide, penalty, feedback time, collected, rivals.
    this.s.state=[0,0,0,35,0,0,0,0,0,2.5,4.7,7.4];
    this.s.selected=1;
    this.s.objects=new Array<number>(this.count*2).fill(0);
    this.s.note='左手换道，右手发车，收集闪电冲刺。';
    this.cancel();
  }
  protected validSnapshot():boolean {
    const s=this.s;
    return s.phase<=1&&s.selected>=0&&s.selected<3&&s.state[0]>=0&&s.state[0]<=this.route.length*2+1&&
      s.objects.every((n:number)=>n===0||n===1);
  }
  private rank():number {
    const a=this.s.state;
    return 1+Number(a[9]>a[0])+Number(a[10]>a[0])+Number(a[11]>a[0]);
  }
  status():string {
    const a=this.s.state;
    return (a[0]<this.route.length?'1':'2')+'/2 圈  ·  第 '+this.rank()+' 名  ·  能量 '+Math.round(a[3]);
  }
  meter():number {return this.s.state[0]/(this.route.length*2);}
  labels():string[]{return ['左移','漂移',this.s.phase?'冲刺':'发车','刹车','右移'];}
  private note(text:string,duration:number=.98):void {this.s.note=text;this.s.state[7]=duration;}
  action(i:number):void {
    const s=this.s,a=s.state;
    if(s.end)return;
    if(i===0||i===4){s.selected=limit(s.selected+(i===0?-1:1),0,2);return;}
    if(!s.phase){
      if(i===2){s.phase=1;this.note('自动前进，黄色闪电可以补能。',1.6);this.cue='boost';}
      return;
    }
    if(i===3){a[1]*=.59;a[4]=0;this.note('刹车避让');return;}
    if(i===2&&a[4]<=0){
      if(a[3]<35){this.note('需要 35 能量，试试漂移。');return;}
      a[3]-=35;a[4]=1.48;this.cue='boost';this.note('加速中！穿过锥桶不会减速。');return;
    }
    if(i===1&&a[5]<=0&&a[4]<=0){
      a[5]=1.17;
      if(Math.abs(this.route.bend(a[0]))>.17){
        a[3]=Math.min(100,a[3]+18);this.note('漂亮过弯！能量 +18');this.cue='star';
      }else{a[1]*=.69;this.note('等入弯再漂移，直路更适合冲刺。');}
    }
  }
  touch(_x:number,_y:number,dx:number,_dy:number,e:number):void {
    if(!e){this.gesture=true;this.anchor=this.s.selected;}
    if(this.gesture)this.s.selected=limit(this.anchor+Math.round(dx*6.5),0,2);
    if(e===2)this.gesture=false;
  }
  charged():boolean {return this.s.state[3]>=35 && this.s.state[4]<=0;}
  press(i:number,down:boolean):void {
    if(i===3)this.braking=down;
    if(i===0||i===4){
      if(down){this.direction=i;this.held=.31;}
      else if(this.direction===i)this.direction=-1;
    }
    if(down)this.action(i);
  }
  cancel():void {this.gesture=false;this.direction=-1;this.braking=false;this.held=0;}
  private rival(i:number):number {
    return LANE[i]+.39*Math.sin(this.s.elapsed*(.82+i*.42)+i*1.3);
  }
  private obstacle(i:number):boolean {return (i+this.stage)%3===1 || (this.stage>1 && i%5===2);}
  private lane(i:number):number {return LANE[(i*2+Math.floor(i/3)+this.stage+1)%3];}
  private distance(i:number):number {return this.route.length*(i+.82)/this.count;}
  step(dt:number):void {
    const s=this.s,a=s.state;
    for(let i=4;i<=7;i++)a[i]=Math.max(0,a[i]-dt);
    if(this.direction>=0){
      this.held-=dt;
      if(this.held<=0){this.action(this.direction);this.direction=-1;}
    }
    const speed=this.braking?2:a[4]>0?18.7:a[6]>0?6.5:11.9;
    a[1]+=limit(speed-a[1],-dt*11,dt*9);
    a[0]+=dt*a[1];
    a[2]+=limit(LANE[s.selected]-a[2],-dt*7.9,dt*7.9);
    for(let j=0;j<3;j++){
      a[9+j]+=dt*Math.min(2+s.elapsed*7,11.16+j*.87+this.stage*.32+.38*Math.sin(.67*s.elapsed+j));
      if(a[4]<=0&&a[6]<=0&&Math.abs(a[0]-a[9+j])<1.12 && Math.abs(a[2]-this.rival(j))<1.12){
        a[6]=.58;a[1]*=.73;this.note('碰到对手，试试换道超车。');this.cue='bounce';
      }
    }
    const i=Math.floor(a[0]*this.count/this.route.length);
    for(let j=Math.max(0,i-1);j<=i&&j<s.objects.length;j++){
      if(s.objects[j]||Math.abs(a[0]-this.distance(j))>.85||Math.abs(a[2]-this.lane(j))>.95)continue;
      s.objects[j]=1;
      if(!this.obstacle(j)){
        a[8]++;a[3]=Math.min(100,a[3]+25);this.cue='star';this.note('捡到闪电！能量 +25');
      }else if(a[4]<=0){
        a[6]=.67;a[1]*=.44;this.cue='bounce';this.note('碰到锥桶，速度下降。');
      }else this.note('冲破路障！');
    }
    if(a[7]===0){
      const turn=this.route.bend(a[0]);
      this.note(Math.round(a[1]*3.6)+' km/h   '+(Math.abs(turn)>.17?(turn>0?'右弯':'左弯')+'，可以漂移':'直道，适合冲刺'),.21);
    }
    if(a[0]>=2*this.route.length){
      const place=this.rank(),score=(5-place)*350+a[8]*50+Math.max(0,Math.round(35-s.elapsed)*16);
      this.end(place<=3,'第 '+place+' 名 · '+s.elapsed.toFixed(1)+' 秒 · '+a[8]+' 枚闪电',score,place<=2);
    }
  }
  private course(g:Scene,car:Sample):void {
    const nodes=this.route.nodes;
    g.box(0,-.26,0,100,.18,100,FIELDS[this.stage],0,4);
    for(let i=0;i<nodes.length;i++){
      const p=nodes[i],q=nodes[(i+1)%nodes.length];
      const u=p.x-car.x,v=p.z-car.z;
      if(u*car.dx+v*car.dz< -11||u*u+v*v>2300)continue;
      const x=(p.x+q.x)*.5,z=(p.z+q.z)*.5;
      const d=length2(q.x-p.x,q.z-p.z)*.5;
      const dx=(q.x-p.x)/(2*d),dz=(q.z-p.z)/(2*d);
      const yaw=Math.atan2(dx,dz);
      g.box(x,-.066,z,4.06,.069,d+.69,0x65657A,yaw,6);
      for(const side of [-1,1]){
        g.box(x-dz*side*3.71,.06,z+dx*side*3.71,.235,.078,d+.215,
          (i>>1)%2?0xF8EAD0:0xEA614D,yaw);
        if(i%2===0)g.box(x-dz*side*1.06,.016,z+dx*side*1.06,.043,.013,d*.76,0xFFF0BB,yaw);
        if(i%4===0){
          const offset=side*(7.9+1.3*Math.sin(i));
          const size=1.58+.52*Math.sin(i*1.73);
          g.tree(x-dz*offset,-.08,z+dx*offset,size,this.stage===4?2:(this.stage+(i>>2))%3);
        }
        if(i%18===5)g.flag(x-dz*side*4.7,0,z+dx*side*4.7,1.76,side===1?0xD64E3B:0x269895);
      }
    }
    const start=nodes[0];
    for(let j=0;j<14;j++)for(let k=0;k<2;k++){
      g.box(start.x-3.25+j*.5,.024,start.z-.25+k*.5,.25,.01,.25,(j+k)%2?0x322841:0xFFF7DE);
    }
    this.hills(g);
  }
  private hills(g:Scene):void {
    // Ring the circuit rather than attaching cloud props to the moving camera.
    for(let i=0;i<18;i++){
      const a=i*Math.PI/9;
      const r=[44,47,52,49,50,55][this.stage]+(i%3)*2;
      const x=Math.sin(a)*r,z=Math.cos(a)*r;
      const height=4.2+Math.sin(i*4)*2.4;
      g.part(5,x,-1.38,z,10.7,height,11.4,this.stage===4?0xC5EAF5:i%2?0x518F76:0x74B387);
      if(i%3!==0)g.cloud(x,6+.98*Math.sin(i*3.14+2),z,2.76);
    }
    const start=this.route.nodes[0];
    const yaw=start.yaw;
    for(const f of [-1,1]){
      const x=start.x-start.dz*f*4.13,z=start.z+start.dx*f*4.13;
      g.box(x,2.6,z,.16,2.62,.23,0x35736A,yaw);
      g.box(x,.48,z,.39,.53,.45,0xFFEAB4,yaw);
      g.ball(x,5.71,z,.243,0xFFCE52);
    }
    g.box(start.x,5.08,start.z,4.32,.452,.23,0x247871,yaw);
    for(let j=-8;j<=8;j++){
      for(let k=0;k<2;k++){
        const x=start.x-start.dz*j*.43,z=start.z+start.dx*j*.43;
        g.box(x,4.87+k*.422,z,.219,.209,.25,(k+j)%2?0xFFF0C6:0x243340,yaw);
      }
    }
  }
  private pickups(g:Scene):void {
    const s=this.s,a=s.state;
    for(let i=0;i<s.objects.length;i++){
      const d=this.distance(i);
      if(s.objects[i]||d<a[0]-2||d>a[0]+29)continue;
      const p=this.route.sample(d,this.lane(i));
      if(this.obstacle(i)){
        g.shadow(p.x,.01,p.z,.78);
        g.box(p.x,.105,p.z,.49,.1,.49,0xD33925,p.yaw);
        g.part(3,p.x,.68,p.z,.465,.68,.465,0xF55527);
        g.part(3,p.x,.86,p.z,.296,.43,.296,0xFFF2DB);
        g.part(3,p.x,1.04,p.z,.216,.312,.216,0xF35626);
      }else{
        const y=1.12+.12*Math.sin(g.time*4+i);
        g.shadow(p.x,.015,p.z,.56);
        g.part(4,p.x,y,p.z,.55,.62,.55,0xFFC04A,3,p.yaw,1.57);
        for(const f of [-1,1])g.part(1,p.x+f*p.dz*.017,y+f*.126,p.z-f*p.dx*.017,.069,.184,.064,0xFFDF36,3,p.yaw,0,-.61);
        g.box(p.x,y,p.z,.15,.049,.08,0xFFDF36,p.yaw,3);
      }
    }
  }
  draw(g:Scene):void {
    const s=this.s,a=s.state;
    const p=this.route.sample(a[0],a[2]);
    const f=this.route.sample(a[0]+3.52,a[2]*.7);
    const boost=a[4]>0;
    const back=g.aspect<1.27?6.15:g.aspect>1.68?5.04:5.56;
    g.camera(p.x-back*p.dx,3.75,p.z-back*p.dz,f.x,.593,f.z,
      .852+(boost?.052:0)+Math.max(0,1.3-g.aspect)*.29,0xA5D8F3);
    this.course(g,p);
    this.pickups(g);
    for(let i=0;i<3;i++){
      if(a[i+9]<a[0]-3.3 || a[i+9]>a[0]+38)continue;
      const q=this.route.sample(a[i+9],this.rival(i));
      g.shadow(q.x,.016,q.z,1.08);
      g.part(21,q.x,.038,q.z,.91,.91,.91,i+1,-a[i+9]*5,q.yaw);
    }
    const drift=Math.sin(a[5]*Math.PI/1.17)*Math.sign(this.route.bend(a[0]));
    const lean=LANE[s.selected]-a[2];
    g.shadow(p.x,.018,p.z,1.17);
    g.part(21,p.x,.052,p.z,.98,.98,.98,0,-a[0]*5,p.yaw-drift*.5-lean*.105,0,-.048*lean+.054*drift);
    for(const sign of [-1,1]){
      if(boost||a[5]>0)for(let j=0;j<4;j++){
        const z=.99+j*.285+.15*Math.sin(g.time*27+j);
        g.ball(p.x-p.dx*z+sign*p.dz*.42,.258,p.z-p.dz*z-sign*p.dx*.42,
          (.164-j*.031)*(boost?1:.6),boost?(j%2?0x6FE2FA:0xFFFDF2):0xFFC448);
      }
    }
  }
}
