import { Play, around, series, clamp } from '../Play';

export class RiverBoat extends Play {
  id: string = 'riverBoat';
  help: string = '小船每次带你和最多一件同行物。选同岸伙伴，再按划船，也可以独自划回。无人看管时狐狸会追鸡，小鸡会吃谷。';
  setup():void {this.s.cells=[0,0,0];this.s.note='从左岸出发，把三位伙伴安全送到右岸。';}
  buttons():string[]{return [this.s.selected<0?'独自划船':'一起过河'];}
  status():string{return (this.s.tool?'船在右岸':'船在左岸')+'   已划 '+this.s.steps+' 次';}
  mastered():boolean{return this.s.steps<=9;}
  tap(i:number):void {
    const s=this.s;
    if(i>=0){
      if(s.cells[i]!==s.tool){this.warn('先选和船在同一岸的伙伴。');return;}
      s.selected=s.selected===i?-1:i;return;
    }
    const a=s.cells.slice();
    if(s.selected>=0)a[s.selected]=1-s.tool;
    if(a[1]===s.tool&&(a[0]===a[1]||a[2]===a[1])){
      this.warn(a[0]===a[1]?'不能把狐狸和小鸡留下。':'小鸡会吃光谷子。');return;
    }
    this.move();s.cells=a;s.selected=-1;s.tool=1-s.tool;
    if(a.every((v:number)=>v===1))this.finish(true,'伙伴都到对岸了！',1200-s.steps*20);
  }
  draw():void {
    const s=this.s;
    this.part(-1,109,6,142,348,'','',7);
    for(let k=0;k<3;k++){
      this.part(-1,132,k*116+25,97,76,'','wave');
      this.part(k,s.cells[k]===0?10:254,13+k*114,96,86,'',['+fox','chick','bud'][k],k===s.selected?2:1);
      this.part(-1,s.cells[k]===0?10:254,94+k*114,96,23,['狐狸','小鸡','谷子'][k],'',0,16);
    }
    this.part(-1,s.tool?151:109,124,98,98,'','boat');
  }
}
