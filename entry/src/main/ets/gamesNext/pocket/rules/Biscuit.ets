import { Play, around, series, clamp } from '../Play';

export class Biscuit extends Play {
  id: string = 'biscuit';
  help: string = '点一块饼干，吃掉它和右下方整片矩形内的饼干。和电脑轮流吃，谁被迫吃左上角的苦饼干谁输。浅色点表示电脑刚吃掉的位置。';
  setup():void {
    const s=this.s;s.values=[4+this.rand(2),4+this.rand(2)];
    s.cells=series(25).map((v:number)=>v%5<s.values[0]&&Math.floor(v/5)<s.values[1]?1:0);
  }
  status():string{return '还剩 '+this.s.cells.filter((v:number)=>v===1).length+' 片    你先选';}
  mastered():boolean{return this.s.steps<=6;}
  bite(i:number,player:number):void {
    const s=this.s;
    s.cells.forEach((v:number,j:number)=>{
      if(v===1 && j%5>=i%5&&Math.floor(j/5)>=Math.floor(i/5)){
        s.cells[j]=player===1?0:2;
      }else if(v===2)s.cells[j]=0;
    });
    if(s.cells.filter((v:number)=>v===1).length===1){
      this.finish(player===1,player===1?'只把苦味留给了电脑。':'你面前只剩苦饼干。');
    }
  }
  tap(i:number):void {
    const s=this.s;
    if(s.cells[i]!==1)return;
    if(!i){this.warn('这是苦饼干，先选别的。');return;}
    this.move();this.bite(i,1);
    if(s.end)return;
    const list=series(24,1).filter((j:number)=>s.cells[j]===1);
    const win=list.find((j:number)=>list.every((k:number)=>k%5>=j%5&&Math.floor(k/5)>=Math.floor(j/5)));
    this.bite(win===undefined?list[this.rand(list.length)]:win,2);
  }
  draw():void {
    this.s.cells.forEach((v:number,i:number)=>{
      if(v===1)this.tile(i,5,'',i?'+cookie':'+bitter',i?0:5);
      else if(v===2)this.tile(i,5,'·','',4);
    });
  }
}
