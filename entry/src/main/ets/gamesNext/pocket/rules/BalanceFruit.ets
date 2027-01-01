import { Play, around, series, clamp } from '../Play';

export class BalanceFruit extends Play {
  id: string = 'balanceFruit';
  help: string = '九枚松果中有一枚较重。依次点松果放到左盘、右盘、取下。两边数量相同再称，最多三次。切到猜答案并点一枚。先分成三组各三枚，称两组试试。';
  setup():void {this.s.cells=new Array<number>(9).fill(0);this.s.selected=this.rand(9);}
  buttons():string[]{return ['称一次','清盘',this.s.tool?'继续分组':'猜答案'];}
  status():string{return '已称 '+this.s.steps+' / 3    '+(this.s.tool?'选择重果':'左黄 · 右绿');}
  mastered():boolean{return this.s.steps<=2;}
  tap(i:number):void {
    const s=this.s;
    if(i>=0){
      if(s.tool){this.finish(i===s.selected,'重松果是 '+(s.selected+1)+' 号。',i===s.selected?1000-100*s.steps:0);return;}
      s.cells[i]=(s.cells[i]+1)%3;return;
    }
    if(i===-3){s.tool=1-s.tool;return;}
    if(i===-2){s.cells.fill(0);s.tool=0;return;}
    if(s.steps>=3){s.tool=1;this.warn('称完三次，请点出答案。');return;}
    const left=series(9).filter((k:number)=>s.cells[k]===1);
    const right=series(9).filter((k:number)=>s.cells[k]===2);
    if(!left.length||left.length!==right.length){this.warn('左右两边要放相同数量。');return;}
    this.move();
    s.path.push(Number(left.map((v:number)=>v+1).join('')),s.cells[s.selected],
      Number(right.map((v:number)=>v+1).join('')));
    s.note=['一样重，重果在盘外。','左盘较重。','右盘较重。'][s.cells[s.selected]];
    s.cells.fill(0);s.tool=s.steps===3?1:0;
  }
  draw():void {
    const s=this.s;
    for(let k=0;k<3;k++){
      const a=s.path;
      this.part(-1,24,8+31*k,312,29,k<s.steps?
        String(a[k*3])+'   '+['＝','＞','＜'][a[k*3+1]]+'   '+a[k*3+2]:'第 '+(k+1)+' 次','',k<s.steps?1:4,16);
    }
    s.cells.forEach((v:number,i:number)=>{
      const x=20+i%3*109;const y=109+Math.floor(i/3)*82;
      this.part(i,x,y,101,76,'','',v?v+1:1);
      this.part(-1,x+3,y+13,48,50,'','+nut');
      this.part(-1,x+50,y+15,46,45,(v===1?'左':v===2?'右':'')+(i+1),'',0,17);
    });
  }
}
