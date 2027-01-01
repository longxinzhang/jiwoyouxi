// Shared compact command buffer. Coordinates use Y up and +Z facing the player.
// Dimensions are half-extents. The native bridge copies only the written range.
export interface NativeStage {
  present: (data: ArrayBuffer) => number;
}

export class Scene {
  readonly data: Float32Array = new Float32Array(12288);
  private end: number = 12;
  aspect: number = 1;
  time: number = 0;
  dark: boolean = false;
  limit: number = 1280;

  begin(aspect: number, time: number, dark: boolean, limit: number): void {
    this.end = 12;
    this.time = time;
    this.dark = dark;
    this.aspect = aspect;
    this.limit = limit;
  }

  // Reframe the subject without clipping the world outside the safe play area.
  frame(x:number,y:number,w:number,h:number,ww:number,wh:number):void {
    this.aspect=w/h;
    this.part(22,w/ww,h/wh,(2*x+w)/ww-1,1-(2*y+h)/wh,0,0,0);
  }

  camera(x: number, y: number, z: number, ax: number, ay: number, az: number, fov: number,
    sky: number = 0xBEE6E5): void {
    const a = this.data;
    a[0]=x; a[1]=y; a[2]=z; a[3]=ax; a[4]=ay; a[5]=az;
    a[6]=fov; a[7]=this.time; a[8]=this.dark ? 1:0;
    a[9]=this.dark ? 0x293F59 : sky; a[10]=this.limit;
  }

  finish(): Float32Array {
    this.data[11]=this.end;
    return this.data;
  }

  part(kind: number,x: number,y: number,z: number,w: number,h: number,d: number,
    color: number,style: number = 0,yaw: number = 0,pitch: number = 0,roll: number = 0): void {
    const a=this.data;
    const i=this.end;
    if (i+12>a.length) return;
    a[i]=kind; a[i+1]=x; a[i+2]=y; a[i+3]=z; a[i+4]=w; a[i+5]=h; a[i+6]=d;
    a[i+7]=yaw; a[i+8]=pitch; a[i+9]=roll; a[i+10]=color; a[i+11]=style;
    this.end+=12;
  }

  box(x: number,y: number,z: number,w: number,h: number,d: number,color: number,
    yaw: number = 0,style: number = 0): void {
    this.part(1,x,y,z,w,h,d,color,style,yaw);
  }

  ball(x: number,y: number,z: number,r: number,color: number): void {
    this.part(0,x,y,z,r,r,r,color);
  }

  shadow(x: number,y: number,z: number,r: number,depth: number = 0): void {
    this.part(10,x,y+.012,z,r,.01,depth || r*.78,0);
  }

  bird(x: number,y: number,z: number,r: number,yaw: number,pose: number = 0,action: number = 0,
    tilt: number = 0): void {
    this.part(20,x,y,z,r,r,r,pose,action,yaw,0,tilt);
  }

  tree(x: number,y: number,z: number,r: number,variant: number = 0): void {
    this.shadow(x,y,z,.82*r);
    this.part(2,x,y+.51*r,z,r*.13,r*.51,r*.13,0x985835,5);
    if (variant===2) {
      this.part(3,x,y+1.12*r,z,.61*r,.76*r,.61*r,0x358677);
      this.part(3,x,y+1.7*r,z,.48*r,.73*r,.48*r,0x83C069);
    } else {
      this.part(5,x,y+1.27*r,z,.62*r,.76*r,.65*r,variant===1 ? 0xF2A445:0x68AE61);
      this.part(5,x-.29*r,y+1.64*r,z+.02*r,.41*r,.46*r,.42*r,variant===1 ? 0xFFCE78:0x9DCB65);
      this.part(5,x+.38*r,y+1.42*r,z,.36*r,.48*r,.4*r,variant===1 ? 0xDF743D:0x438F69);
    }
  }

  cloud(x: number,y: number,z: number,r: number): void {
    const c=this.dark?0x7D8AAD:0xFFF7DF;
    this.part(5,x,y,z,r*1.85,r*.36,r*.5,c);
    this.part(5,x-r*.26,y+r*.31,z,r*.87,r*.59,r*.62,c);
  }

  star(x:number,y:number,z:number,r:number):void {
    for(let k=0;k<5;k++){
      const a=k*Math.PI*.4;
      this.part(3,x-Math.sin(a)*r*.42,y+Math.cos(a)*r*.42,z,r*.42,r*.61,r*.29,0xFFC431,0,0,0,a);
    }
    this.part(5,x,y,z,r*.49,r*.49,r*.38,0xFFDF52);
  }

  flag(x: number,y: number,z: number,scale: number,color: number,sideways:boolean=false): void {
    this.part(2,x,y+.8*scale,z,.025*scale,.8*scale,.025*scale,0xFFF6D4);
    if(sideways)this.box(x,y+1.39*scale,z-.31*scale,.04*scale,.18*scale,.31*scale,color);
    else this.box(x+.31*scale,y+1.39*scale,z,.31*scale,.18*scale,.04*scale,color);
    this.ball(x,y+1.64*scale,z,.067*scale,0xFFD352);
  }

  showcase(angle: number, pose: number): void {
    const k=1/Math.min(this.aspect/.61,1);
    this.camera(0,1.297,5.87,0,pose===7?1.346:1.23,0,(pose===7?.566:.506)*k,0xB3B3BE);
    this.box(0,-.24,0,24,.15,22,0xECDEC3,0,13);
    this.box(0,3,-3.9,24,4,.15,0xA29ABB,0,13);
    this.part(2,0,-.116,0,1.5,.115,1.5,0x9D613C);
    this.part(2,0,-.042,0,1.47,.05,1.47,this.dark?0x6A6A7D:0xE4D4C8);
    this.shadow(-.18,.012,-.075,1,.49);
    this.shadow(0,.013,0,.55,.384);
    this.bird(0,.014,0,1,angle,pose,Math.sin(this.time*2.7));

  }
}
