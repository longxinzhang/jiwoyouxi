import { Play, around, series, clamp } from '../Play';

export class MirrorPath extends Play {
  id: string = 'mirrorPath';
  help: string = '点斜镜改变朝向。阳光从左侧太阳向右照，遇到镜子转九十度。让光线抵达右边的花苞。';
  setup():void {
    const s=this.s;
    const r=this.shuffled(series(6));
    const x=1+this.rand(2);
    const y=3+this.rand(2);
    s.selected=r[0]*6;s.tool=r[2]*6+5;
    s.cells=new Array<number>(36).fill(0);
    const m=r[1]>r[0]?1:2;
    const n=r[2]>r[1]?1:2;
    s.cells[s.selected+x]=m;s.cells[6*r[1]+x]=m;
    s.cells[6*r[1]+y]=n;s.cells[6*r[2]+y]=n;
    this.trace();
    const spare=this.shuffled(series(36).filter((i:number)=>!s.path.includes(i)));
    for(const i of spare.slice(0,Math.min(8,3+s.level)))s.cells[i]=this.rand(2)+1;
    s.deck=s.cells.slice();
    for(let i=0;i<36;i++)if(s.cells[i]&&this.rand(2))s.cells[i]=3-s.cells[i];
    s.cells[s.selected+x]=3-m;
    this.trace();
  }
  trace():void {
    const s=this.s;
    let d=0;let p=s.selected;
    const seen:number[]=[];
    s.path=[p];
    while(p!==s.tool&&!seen.includes(p*4+d)){
      seen.push(p*4+d);
      if(s.cells[p])d=s.cells[p]===1?[1,0,3,2][d]:[3,2,1,0][d];
      const next=p+[1,6,-1,-6][d];
      if(!around(p,6).includes(next))break;
      p=next;s.path.push(p);
    }
  }
  mastered():boolean{return this.s.steps<=6;}
  status():string{return '转镜 '+this.s.steps+' 次';}
  tap(i:number):void {
    const s=this.s;
    if(!s.cells[i]){this.warn('请点有斜镜的格子。');return;}
    this.move();s.cells[i]=3-s.cells[i];this.trace();
    if(s.path.includes(s.tool))this.finish(true,'花儿晒到了阳光。');
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((v:number,i:number)=>this.tile(i,6,'',i===s.selected?'firefly':i===s.tool?
      s.end?'flower':'bud':v?'+mirror':'',s.path.includes(i)?8:1,v===2?90:0));
    for(let j=1;j<s.path.length;j++){
      const a=s.path[j-1],b=s.path[j];
      const w=Math.abs(a-b)===1?49:6;
      this.part(-1,40+28*(a%6+b%6)-w/2,40+28*(Math.floor(a/6)+Math.floor(b/6))-(55-w)/2,w,55-w,'','',6);
    }
  }
}
