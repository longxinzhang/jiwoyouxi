import { Play, around, series, clamp } from '../Play';

export class CanalSpin extends Play {
  id: string = 'canalSpin';
  help: string = '点任意渠段顺时针旋转。左上角是水源，绿色底代表已接通。所有田地要连成一片，每个开口都要和相邻的对上。';
  rotate(mask:number):number { return (mask*2)%16+Math.floor(mask/8); }
  link(a:number,b:number):number {
    return b===a-5 ? 1 : b===a+1 ? 2 : b===a+5 ? 4 : 8;
  }
  setup():void {
    const s=this.s;
    s.deck=new Array<number>(25).fill(0);
    const visited=[0];
    while(visited.length<25){
      const roots=visited.filter((i:number)=>around(i,5).some((j:number)=>!visited.includes(j)));
      const i=roots[this.rand(roots.length)];
      const choices=around(i,5).filter((j:number)=>!visited.includes(j));
      const j=choices[this.rand(choices.length)];
      s.deck[i]+=this.link(i,j);
      s.deck[j]+=this.link(j,i);
      visited.push(j);
    }
    s.cells=s.deck.slice();
    for(let i=0;i<25;i++){
      const turns=this.rand(4);
      for(let j=0;j<turns;j++) s.cells[i]=this.rotate(s.cells[i]);
    }
    this.flow();
    if (s.path.length===25) { s.cells[0]=this.rotate(s.cells[0]); this.flow(); }
  }

  flow():void {
    const s=this.s;
    s.path=[0];
    for(let k=0;k<s.path.length;k++){
      const i=s.path[k];
      for(const j of around(i,5)){
        if (!s.path.includes(j) && (s.cells[i]&this.link(i,j)) && (s.cells[j]&this.link(j,i))) s.path.push(j);
      }
    }
  }
  status(): string { return '已灌溉  '+this.s.path.length+' / 25'; }
  tap(i:number):void {
    this.move();
    this.s.cells[i]=this.rotate(this.s.cells[i]);
    this.flow();
    // A spanning tree has 48 ports. All 25 vertices connected consumes all of them.
    if(this.s.path.length===25)this.finish(true,'水渠贯通，所有农田都喝到了水。');
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((mask:number,i:number)=>{
      this.part(i,10+i%5*68,10+Math.floor(i/5)*68,68,68,'','+pipe'+mask,i===0?2:s.path.includes(i)?3:1);
    });
  }
}
