import { Play, around, series, clamp } from '../Play';

export class BarnPush extends Play {
  id: string = 'barnPush';
  help: string = '点小鸡相邻的一格，或用方向键走动。一次只能向前推一箱，不能拉箱子。把所有木箱推上黄色地垫，卡住可以撤销。';
  setup(): void {
    const s=this.s;
    s.cells=series(36).map((i:number)=>[0,5,8,27,30,35].includes(i)?1:0);
    s.deck=s.level<3?[13,16]:[13,16,25];
    s.path=s.deck.slice();
    s.selected=14;
    // Pull from a solved packing, retaining the inverse walk as a solvability witness.
    for(let k=0;k<90;k++){
      const here=s.selected;
      const options=around(here,6).filter((i:number)=>!s.cells[i]&&!s.path.includes(i));
      if(!options.length)break;
      const to=k===0?15:options[this.rand(options.length)];
      const behind=here*2-to;
      const pos=s.path.indexOf(behind);
      if(pos>=0 && around(here,6).includes(behind))s.path[pos]=here;
      s.values.unshift(here);
      s.selected=to;
      if(k>=35 && !s.path.some((i:number)=>s.deck.includes(i)))break;
    }
    if(s.path.every((i:number)=>s.deck.includes(i))){
      s.path=s.deck.slice();s.path[0]=14;s.selected=15;s.values=[14];
    }
  }
  buttons():string[] {return ['← 左','↑ 上','↓ 下','→ 右'];}
  placed():number {return this.s.path.filter((i:number)=>this.s.deck.includes(i)).length;}
  status():string {return '粮箱归位  '+this.placed()+' / '+this.s.path.length;}
  tap(i:number):void {
    const s=this.s;
    const to=i<0?s.selected+[-1,-6,6,1][-1-i]:i;
    if(!around(s.selected,6).includes(to)||s.cells[to]){this.warn('这里走不通。');return;}
    const box=s.path.indexOf(to);
    const next=2*to-s.selected;
    if(box>=0 && (!around(to,6).includes(next)||s.path.includes(next)||s.cells[next])){
      this.warn('箱子前面要空一格。');return;
    }
    this.move();
    if(box>=0)s.path[box]=next;
    s.selected=to;
    if(this.placed()===s.path.length)this.finish(true,'粮食都入库啦。');
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((v:number,i:number)=>{
      const box=s.path.includes(i);
      const goal=s.deck.includes(i);
      this.tile(i,6,goal&&!box&&i!==s.selected?'◎':'',v?'pebble':i===s.selected?'chick':box?'+crate':'',
        v?4:goal?box?3:2:1);
    });
  }
}
