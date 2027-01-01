import { Scene } from '../Scene';
import { Studio, length2 } from '../Studio';

// Low three bits select the compass direction. The upper bit changes elevation.
// Destinations are laid out in world space. A connection is measured by projecting
// the actual two end points onto the current camera basis.
const GARDENS:number[][]=[
  [1],[7,5],[8,6],[3,11],[13,14,7],[7,0,9],[10,6,4],
  [4,13,10],[14,7,2,1],[5,2,8,15],[11,4,7,9],[12,6,1,11,0]
];
const HUES:number[]=[0x77B3A1,0xE5A65F,0x99ABCC,0xDC8B81,0x82B776];
const QUARTER:number=Math.PI*.25;

class Bridge {
  x:number; y:number; z:number;
  yaw:number; dx:number; dz:number;
  gapX:number; gapY:number; gapZ:number;
  constructor(code:number,sign:number){
    this.yaw=(code%8)*QUARTER;
    const depth=(code<8?3.18:2.36)*sign;
    this.dx=2.03*Math.cos(this.yaw);this.dz=-2.03*Math.sin(this.yaw);
    this.gapX=depth*Math.sin(this.yaw);this.gapZ=depth*Math.cos(this.yaw);
    this.gapY=depth*(code<8?.47:1.06);
    this.x=this.dx*2+this.gapX;this.y=this.gapY;this.z=this.dz*2+this.gapZ;
  }
  distance(yaw:number,pitch:number):number {
    const horizontal=this.gapX*Math.cos(yaw)-this.gapZ*Math.sin(yaw);
    const depth=this.gapX*Math.sin(yaw)+this.gapZ*Math.cos(yaw);
    return length2(horizontal,this.gapY*Math.cos(pitch)-depth*Math.sin(pitch));
  }
}

export class Lens extends Studio {
  id:string='lensGarden';
  names:string[]=['小桥初见','枫叶的背面','高低错落','风车山','借一束光','晚樱回廊',
    '渡云台','倒影茶室','北斗七星','半空灯会','看不见的路','回到小院'];
  help:string='让两个金色圆环在画面上重合。横向滑动或点左右旋转，每次转 45 度。环上下错开时，用高视角和低视角切换。两个环亮起绿色就能过桥。提示会指出下一步方向，每用一次少得 25 分。';
  private get route():number[] {return GARDENS[this.stage];}
  private get bridge():Bridge {return new Bridge(this.route[this.s.selected],this.s.selected%2===0?-1:1);}
  private get yaw():number {return this.s.state[0]*QUARTER;}
  private get pitch():number {return Math.atan(this.s.state[1]===0?.47:1.06);}
  private get connected():boolean {return this.bridge.distance(this.yaw,this.pitch)<.04;}
  private touched:boolean=false;
  prepare():void {
    this.s.state=[0,0,0,Math.atan(.47),0,0,0];
    this.s.note='转动画面，让两座桥头的金环重合。';
    this.touched=false;
  }
  protected validSnapshot():boolean {
    const s=this.s;
    return s.phase<=3&&s.selected>=0&&s.selected<this.route.length&&Number.isInteger(s.state[0])&&
      (s.state[1]===0||s.state[1]===1)&&s.state[4]>=0&&s.state[4]<=1;
  }
  labels():string[]{return ['左转',this.s.state[1]?'低视角':'高视角','过桥','提示','右转'];}
  status():string {
    const s=this.s;
    return '桥 '+(s.selected+1)+'/'+this.route.length+'  ·  '+s.moves+' 步  ·  '+(s.state[1]?'高':'低')+'视角';
  }
  private hint():string {
    const code=this.route[this.s.selected];
    const turns=((code-this.s.state[0])%8+8)%8;
    if(turns)return turns<=4?'往右转 '+turns+' 次，再看圆环。':'往左转 '+(8-turns)+' 次，再看圆环。';
    return '切换到'+(code>=8?'高':'低')+'视角。';
  }
  touch(_x:number,_y:number,dx:number,dy:number,e:number):void {
    if(!e){this.touched=!this.s.phase;return;}
    if(!this.touched||e!==2)return;
    this.touched=false;
    if(Math.abs(dx)>.065&&Math.abs(dx)>Math.abs(dy)*.67)this.action(dx>0?4:0);
    else if(Math.abs(dy)>.07)this.action(1);
    else if(this.connected)this.action(2);
  }
  cancel():void {this.touched=false;}
  action(i:number):void {
    const s=this.s,a=s.state;
    if(s.end||s.phase)return;
    if(i===2||i===3){
      if(!this.connected){
        if(i===3){s.note=this.hint();if(!a[6])a[5]++;a[6]=1;}
        else {s.note='桥还没连上，试着让两个环重合。';this.cue='bounce';}
        return;
      }
      if(i===3){s.note='已经连通，点过桥吧。';return;}
      a[4]=0;s.phase=2;this.cue='star';s.note='桥接好了，出发！';return;
    }
    a[2]=this.yaw;a[3]=this.pitch;a[4]=0;
    if(i===0||i===4)a[0]+=i===0?-1:1;
    if(i===1)a[1]=1-a[1];
    a[6]=0;s.moves++;s.phase=1;s.note='留意两个环的水平和高度差。';
  }
  step(dt:number):void {
    const s=this.s,a=s.state;
    a[4]=Math.min(1,a[4]+dt/(s.phase===1?.28:s.phase===2?1.35:.45));
    if(a[4]<1)return;
    if(s.phase===1){
      s.phase=0;
      if(this.connected){s.note='两环合一！点过桥，或轻触画面。';this.cue='star';}
      else if(Math.abs(Math.sin(this.yaw-this.bridge.yaw))<.01)s.note='试试另一种高度，或转去对面。';
    }else if(s.phase===2){
      if(s.selected===this.route.length-1){
        this.end(true,'用 '+s.moves+' 步穿过 '+this.route.length+' 座空中桥。',Math.max(100,this.route.length*515-s.moves*12-a[5]*25),s.moves<=4);
      }else{
        s.selected++;a[6]=0;s.phase=3;a[4]=0;s.note='新的断桥出现了，继续找角度。';
      }
    }else s.phase=0;
  }
  private island(g:Scene,x:number,y:number,z:number,hue:number,goal:boolean):void {
    g.part(2,x,y-.27,z,1.29,.254,1.29,hue);
    g.part(2,x,y-.58,z,1.13,.105,1.13,0xFAD285);
    g.part(3,x,y-1.71,z,1.08,1.08,1.08,0x9B7264,0,0,Math.PI);
    g.part(2,x,y-.049,z,1.17,.061,1.17,0xFFF1C6);
    g.part(4,x,y+.022,z,1.08,.086,1.08,hue);
    const bridge=this.bridge;
    const xx=x+(goal?1:-1)*bridge.dx*.46,zz=z+(goal?1:-1)*bridge.dz*.46;
    if(goal){
      g.flag(xx,y,zz,.93,0xDA5050);
      g.star(x,y+1.02+.08*Math.cos(g.time*3),z,.39);
    }else{
      g.part(5,xx,y+.12,zz,.23,.22,.21,0x5B9262);
      g.part(5,xx+.16,y+.17,zz-.12,.16,.17,.17,0xBAD867);
      g.ball(xx+.025,y+.34,zz,.082,0xFA9E6D);
    }
    for(let k=0;k<5;k++){
      const t=g.time*.46+k*1.256;
      g.ball(x+1.37*Math.cos(t),y-.45-.39*Math.sin(2*t),z+1.37*Math.sin(t),.063,0xFFE093);
    }
  }
  private pier(g:Scene,b:Bridge,sign:number,joined:boolean):void {
    const x=sign===1?0:b.x,y=sign===1?0:b.y,z=sign===1?0:b.z;
    for(let j=0;j<5;j++){
      const f=sign*(.495+j*.108);
      g.box(x+b.dx*f,y-.057,z+b.dz*f,.111,.096,.417,j%2?0xCE8648:0xEBAF60,b.yaw,5);
    }
    const px=x+b.dx*sign,pz=z+b.dz*sign;
    g.part(2,px,y+.016,pz,.43,.09,.43,joined?0x32C786:0xF5A139);
    if(this.s.phase!==2)g.part(4,px,y+.484,pz,.424,.455,.424,joined?0x34F393:0xFFB21F,9,this.yaw,1.57-this.pitch);
    if(joined&&this.s.phase!==2)g.ball(px,y+.49,pz,.128,0x8CFFBC);
  }
  private scenery(g:Scene):void {
    g.box(0,-5.11,0,60,.16,60,g.dark?0x405671:0x92C5CA,0,17);
    for(let i=0;i<8;i++){
      const a=QUARTER*i+.26*this.stage;
      const x=Math.sin(a)*9.35,z=Math.cos(a)*9.35;
      g.part(3,x,-4.24,z,1.67,1.98,1.67,HUES[(i+this.stage)%5],0,0,Math.PI);
      g.part(2,x,-2.3,z,1.81,.12,1.81,0xFFD897);
      g.tree(x,-2.18,z,.94,i%3);
      g.cloud(.81*x,-3.6+.52*Math.sin(g.time*.56+i),.81*z,1.46);
    }
    for(let k=0;k<16;k++){
      const angle=k*2.4+.1*this.stage;
      const x=Math.sin(angle)*4.58,z=Math.cos(angle)*4.58,y=-1.6+2*Math.sin(k*9+.28*g.time);
      g.part(5,x,y,z,.145,.198,.145,k%3?0xF6A159:0xFFE5A9,3);
      g.part(2,x,y+.19,z,.098,.04,.098,0x805242);
      g.part(2,x,y-.25,z,.028,.09,.028,0xC25340);
    }
  }
  draw(g:Scene):void {
    const s=this.s,a=s.state,b=this.bridge;
    const f=a[4]*a[4]*(3-2*a[4]);
    const yaw=s.phase===1?a[2]+(this.yaw-a[2])*f:this.yaw;
    const pitch=s.phase===1?a[3]+(this.pitch-a[3])*f:this.pitch;
    const focus=s.phase===3?f*.5:.5;
    const x=b.x*focus,y=b.y*focus+.18,z=b.z*focus;
    const r=16*Math.cos(pitch);
    g.camera(x+Math.sin(yaw)*r,y+16*Math.sin(pitch),z+Math.cos(yaw)*r,x,y,z,
      -Math.max(8.9,8.84/g.aspect),0xFBCE9F);
    this.scenery(g);
    this.island(g,0,0,0,HUES[this.stage%5],false);
    this.island(g,b.x,b.y,b.z,HUES[(this.stage+2)%5],true);
    const link=s.phase!==1&&this.connected;
    this.pier(g,b,1,link);
    this.pier(g,b,-1,link);
    const walk=s.phase===2?a[4]:s.end===1?1:0;
    // The middle sixth travels precisely along the line of sight, keeping the
    // projected footfall continuous as the player changes depth.
    const tunnel=Math.max(0,Math.min(1,(walk-.41667)*6));
    const progress=2.4*(walk-tunnel/6);
    const px=progress*b.dx+tunnel*b.gapX,pz=progress*b.dz+tunnel*b.gapZ,py=b.gapY*tunnel;
    const bob=Math.sin(walk*Math.PI*12);
    g.shadow(px,py+.07,pz,.49);
    g.bird(px,py+.062+Math.abs(bob)*.052,pz,.57,s.phase===2?b.yaw+Math.PI*.5:yaw+.22,s.phase===2?4:0,bob);
  }
}
