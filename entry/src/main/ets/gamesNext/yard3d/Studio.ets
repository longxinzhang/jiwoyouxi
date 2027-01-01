import { Scene } from './Scene';

export function limit(v:number,a:number,b:number):number { return Math.max(a,Math.min(b,v)); }
export function length2(x:number,z:number):number { return Math.sqrt(x*x+z*z); }

export class Round {
  level: number = 1;
  points: number = 0;
  end: number = 0;
  elapsed: number = 0;
  phase: number = 0;
  moves: number = 0;
  note: string = '';
  state: number[] = [];
  objects: number[] = [];
  selected: number = 0;
  pending: number = 0;
  master: boolean = false;
}

export abstract class Studio {
  abstract id:string;
  abstract help:string;
  abstract names:string[];
  abstract prepare():void;
  abstract draw(g:Scene):void;
  abstract action(i:number):void;
  abstract status():string;
  abstract labels():string[];
  s:Round = new Round();
  cue:string='';
  landscape:boolean=false;
  active():boolean {return this.s.phase>0&&!this.s.end;}
  ribbon():string {return '';}
  meterColor():string {return '#FFCF5D';}
  meter():number {return -1;}
  idle(_dt:number):void {}
  step(_dt:number):void {}
  // Normalized screen coordinates, deltas since the beginning of a gesture.
  touch(_x:number,_y:number,_dx:number,_dy:number,_event:number):void {}
  cancel():void {}
  press(i:number,down:boolean):void {if(down)this.action(i);}
  steer(_x:number,_y:number):void {}
  charged():boolean {return false;}
  get stage():number {return (this.s.level-1)%this.names.length;}
  newRound(level:number):void {
    this.s=new Round();
    this.s.level=level;
    this.prepare();
    this.cue='';
  }
  end(pass:boolean,reason:string,points:number,master:boolean):void {
    if(this.s.end)return;
    this.s.end=pass?1:2;
    this.s.note=reason;
    this.s.points=Math.max(0,Math.floor(points));
    this.s.master=pass&&master;
    this.s.phase=0;
    this.cue=pass?'win':'miss';
  }
  advance(dt:number):void {
    // Bounded fixed-size steps prevent tunnelling and huge catch-up work after layout changes.
    if(!Number.isFinite(dt)||dt<0)return;
    let left=Math.min(dt,.1);
    while(left>0.000001&&this.active()){
      const stride=Math.min(left,1/100);
      this.s.elapsed+=stride;
      this.step(stride);
      left-=stride;
    }
  }
  protected validSnapshot():boolean {return true;}
  save():string {return JSON.stringify(this.s);}
  restore(raw:string):boolean {
    try{
      const r=JSON.parse(raw) as Round;
      if(!r||!Number.isInteger(r.level)||r.level<1||r.level>100000||
        !Array.isArray(r.state)||!Array.isArray(r.objects)||r.objects.length>512||
        !r.state.every((v:number)=>Number.isFinite(v)&&Math.abs(v)<1e8)||!r.objects.every((v:number)=>Number.isFinite(v))||
        ![0,1,2].includes(r.end)||!Number.isInteger(r.phase)||r.phase<0||
        !Number.isInteger(r.moves)||r.moves<0||!Number.isFinite(r.elapsed)||r.elapsed<0||
        !Number.isInteger(r.points)||r.points<0||typeof r.note!=='string'||
        typeof r.master!=='boolean'||!Number.isFinite(r.pending)||!Number.isInteger(r.selected))return false;
      const old=this.s;
      this.newRound(r.level);
      const expected=this.s;
      this.s=r;
      if(expected.state.length!==r.state.length||expected.objects.length!==r.objects.length||
        r.pending<0||(!r.end&&r.pending>0)||(r.end>0&&r.phase!==0)||!this.validSnapshot()){
        this.newRound(old.level);
        this.s=old;return false;
      }
      this.cancel();
      return true;
    }catch(_){return false;}
  }
}
