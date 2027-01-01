import { Play, around, series, clamp } from '../Play';

export class IceGlide extends Play {
  id: string = 'iceGlide';
  help: string = '点同一行或同一列的格子定方向，也可用方向键。滑到石头或湖边才会停，沿途收星。集齐三颗星后停在小窝上。';
  glideFrom(pos:number,d:number):number[] {
    const route:number[]=[];
    while(around(pos,6).includes(pos+d)&&!this.s.cells[pos+d]){
      pos+=d;route.push(pos);
    }
    return route;
  }
  setup():void {
    const s=this.s;
    s.cells=new Array<number>(36).fill(0);
    for(const i of this.shuffled(series(35,1)).slice(0,6))s.cells[i]=1;
    const visited:number[]=[];
    let pos=0;
    s.selected=0;
    for(let k=0;k<22;k++){
      const dirs=[-1,-6,6,1].filter((d:number)=>this.glideFrom(pos,d).length>0);
      if(!dirs.length)break;
      const dir=dirs[this.rand(dirs.length)];
      s.values.push(dir);
      const route=this.glideFrom(pos,dir);
      for(const i of route)if(i && !visited.includes(i))visited.push(i);
      pos=route[route.length-1];
      if(k>8 && pos!==0 && visited.length>=9)break;
    }
    if(visited.length<5 || !pos){
      s.cells=new Array<number>(36).fill(0);
      s.values=[6,1,-6,-1,6];s.deck=[12,34,11];s.tool=30;return;
    }
    s.tool=pos;
    s.deck=this.shuffled(visited.filter((i:number)=>i!==pos)).slice(0,3);
  }
  buttons():string[] {return ['← 左','↑ 上','↓ 下','→ 右'];}
  status():string {return this.s.deck.length?'还剩 '+this.s.deck.length+' 颗星':'滑回小窝';}
  tap(i:number):void {
    const s=this.s;
    let d=0;
    if(i<0)d=[-1,-6,6,1][-i-1];
    else if(i%6===s.selected%6)d=i>s.selected?6:-6;
    else if(Math.floor(i/6)===Math.floor(s.selected/6))d=i>s.selected?1:-1;
    if(!d||i===s.selected){this.warn('请指向一条直线。');return;}
    const route=this.glideFrom(s.selected,d);
    if(!route.length){this.warn('这个方向被挡住了。');return;}
    this.move();
    s.selected=route[route.length-1];
    s.path=route;
    s.deck=s.deck.filter((q:number)=>!route.includes(q));
    if(!s.deck.length && s.selected===s.tool)this.finish(true,'带着星光平安上岸。');
  }
  draw():void {
    const s=this.s;
    for(let i=0;i<36;i++){
      this.tile(i,6,'',i===s.selected?'duck':s.cells[i]?'pebble':i===s.tool?'nest':s.deck.includes(i)?'star':'',
        i===s.tool?2:s.path.includes(i)?1:7);
    }
  }
}
