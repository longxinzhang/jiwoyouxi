import { Play, around, series, clamp } from '../Play';

export class RingTower extends Play {
  id: string = 'ringTower';
  help: string = '选一根柱子，再点目标柱，每次移动最上面一个环。大环不能压在小环上。把所有环移到最右边。连续过关会增加到六环。';
  setup():void {
    this.s.cells=new Array<number>(Math.min(6,2+this.s.level)).fill(0);
    this.s.note='最少 '+(Math.pow(2,this.s.cells.length)-1)+' 步可以移完。';
  }
  status():string {return this.s.cells.length+' 环    已移 '+this.s.steps+' 步';}
  buttons():string[]{return ['左柱','中柱','右柱'];}
  activeKey():number{return this.s.selected;}
  tap(i:number):void {
    const s=this.s;
    const to=i<0?-i-1:i;
    const target=s.cells.indexOf(to);
    if(s.selected===to){s.selected=-1;return;}
    if(s.selected<0){if(target>=0)s.selected=to;else this.warn('这根柱子上没有环。');return;}
    const top=s.cells.indexOf(s.selected);
    if(target>=0 && target<top){this.warn('大环不能放在小环上面。');return;}
    this.move();
    s.cells[top]=to;
    s.selected=-1;
    if(s.cells.every((v:number)=>v===2))this.finish(true,'移塔完成，共走了 '+s.steps+' 步。',
      1000+Math.pow(2,s.cells.length)*4-s.steps*4);
  }
  draw():void {
    const s=this.s;
    for(let k=0;k<3;k++){
      const x=66+k*114;
      this.part(k,x-54,24,108,290,'','',k===s.selected?2:1);
      this.part(-1,x-7,68,14,208,'','',13);
      this.part(-1,x-48,269,96,12,'','',13);
      let h=0;
      for(let i=s.cells.length-1;i>=0;i--){
        if(s.cells[i]===k){
          const w=36+i*12;
          this.part(-1,x-w/2,235-33*h-(k===s.selected && s.cells.indexOf(k)===i?22:0),w,31,String(i+1),'',6+i);
          h++;
        }
      }
      this.part(-1,x-40,283,80,25,['起点','中转','终点'][k],'',0,15);
    }
  }
}
