import { Play, around, series, clamp } from '../Play';

export class Sonar extends Play {
  id: string = 'sonar';
  help: string = '点格子探测，数字表示到宝箱的横向加纵向格数，不含斜走。数字越小越近。开标记可以排除位置，不消耗次数。六次内找到宝箱，越早得分越高。';
  allowUndo:boolean=false;
  setup():void {
    this.s.selected=this.rand(36);
    this.s.cells=new Array<number>(36).fill(-1);
  }
  distance(i:number):number {
    const q=this.s.selected;
    return Math.abs(q%6-i%6)+Math.abs(Math.floor(q/6)-Math.floor(i/6));
  }
  buttons():string[]{return ['探测','标记'];}
  activeKey():number{return this.s.tool;}
  status():string {return '剩余探测 '+(6-this.s.steps)+' 次';}
  tap(i:number):void {
    const s=this.s;
    if(i<0){s.tool=-i-1;return;}
    if(s.cells[i]>=0){this.warn('这里已经探测过了。');return;}
    if(s.tool){s.cells[i]=s.cells[i]===-1?-2:-1;return;}
    if(s.cells[i]===-2){this.warn('先切到标记，取消这个叉号。');return;}
    this.move();
    const d=this.distance(i);
    s.cells[i]=d;
    if(!d)this.finish(true,'第 '+s.steps+' 次找到了宝箱。',1400-180*s.steps);
    else if(s.steps>=6){
      s.cells[s.selected]=0;
      this.finish(false,'宝箱在第 '+(Math.floor(s.selected/6)+1)+' 行第 '+(s.selected%6+1)+' 列。');
    }else s.note='距宝箱还有 '+d+' 格。';
  }
  draw():void {
    this.s.cells.forEach((v:number,i:number)=>this.tile(i,6,v>0?String(v):v===-2?'×':'',v===0?'parcel':'',
      v===0?2:v<0?v===-1?1:4:v<=2?6:v<=4?8:7));
  }
}
