import { Play, around, series, clamp } from '../Play';

export class PaintFlood extends Play {
  id: string = 'paintFlood';
  help: string = '左上角水滴是源头。点棋盘上的任意颜色，把源头连通区域染成该色，合入上下左右的同色邻格。数字与颜色一一对应。在限定步数内统一整片田地。';
  region(cells:number[]):number[] {
    const area=[0];
    for(let k=0;k<area.length;k++){
      for(const j of around(area[k],6)){
        if(cells[j]===cells[0]&&!area.includes(j))area.push(j);
      }
    }
    return area;
  }
  setup():void {
    const s=this.s;
    for(let i=0;i<36;i++)s.cells.push(this.rand(5));
    if(this.region(s.cells).length===36)s.cells[35]=(s.cells[0]+1)%5;
    const model=s.cells.slice();
    let area=this.region(model);
    // Measure a concrete route before choosing the budget. Each chosen colour
    // consumes at least one neighbour until the entire field is wet.
    while(area.length<36){
      let best=0;
      let max=area.length;
      for(let color=0;color<5;color++){
        const temp=model.slice();
        area.forEach((i:number)=>{temp[i]=color;});
        const count=this.region(temp).length;
        if(count>max){max=count;best=color;}
      }
      s.deck.push(best);
      area.forEach((i:number)=>{model[i]=best;});
      area=this.region(model);
    }
    s.tool=s.deck.length+Math.max(0,3-s.level);
  }
  status():string {
    return '已灌溉 '+this.region(this.s.cells).length+' / 36   剩 '+(this.s.tool-this.s.steps)+' 步';
  }
  buttons():string[]{return ['1','2','3','4','5'];}
  activeKey():number{return this.s.cells[0];}
  tap(i:number):void {
    const s=this.s;
    const color=i<0?-i-1:s.cells[i];
    if(color===s.cells[0]){this.warn('选另一种颜色。');return;}
    this.move();
    this.region(s.cells).forEach((k:number)=>{s.cells[k]=color;});
    const count=this.region(s.cells).length;
    if(count===36)this.finish(true,'整片田地都染好了。',1000+(s.tool-s.steps)*80);
    else if(s.steps===s.tool)this.finish(false,'步数用完了，这次灌溉了 '+count+' 格。',count*10);
  }
  draw():void {
    const s=this.s;
    const area=this.region(s.cells);
    s.cells.forEach((v:number,i:number)=>{
      this.tile(i,6,String(v+1),'',v+6);
      if(area.includes(i))this.part(-1,18+(i%6)*56,18+Math.floor(i/6)*56,11,11,'','+drop');
    });
  }
}
