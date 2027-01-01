import { Play, around, series, clamp } from '../Play';

export class FenceDuel extends Play {
  id: string = 'fenceDuel';
  help: string = '你用绿篱笆，电脑用橙篱笆。点两颗钉子之间的短线。谁封上一个小院的最后一边，小院就归谁，还要再走一次。拿到更多小院的一方获胜。';
  setup():void {
    this.s.cells=new Array<number>(24).fill(0);
    this.s.deck=new Array<number>(9).fill(0);
    this.s.note='你先手，点一条浅色虚边。';
  }
  edges(k:number):number[] {
    const v=12+k+Math.floor(k/3);
    return [k,k+3,v,v+1];
  }
  empty(k:number):number[] {
    return this.edges(k).filter((e:number)=>!this.s.cells[e]);
  }
  count(player:number):number {
    return this.s.deck.filter((v:number)=>v===player).length;
  }
  claim(i:number,side:number):number {
    this.s.cells[i]=side;
    let made=0;
    for(let k=0;k<9;k++){
      if(!this.s.deck[k]&&!this.empty(k).length){this.s.deck[k]=side;made++;}
    }
    return made;
  }
  reply():number {
    let choice=-1;
    let best=-100;
    for(const e of this.shuffled(series(24))){
      if(this.s.cells[e])continue;
      let rank=0;
      for(let k=0;k<9;k++){
        const list=this.empty(k);
        if(list.includes(e))rank+=list.length===1?8:list.length===2?-2:0;
      }
      if(rank>best){choice=e;best=rank;}
    }
    return choice;
  }
  tap(i:number):void {
    if(this.s.cells[i])return;
    this.move();
    if(this.claim(i,1))this.s.note='围住了，继续落一条边。';
    else {
      let more=true;
      while(more && this.s.cells.includes(0))more=this.claim(this.reply(),2)>0;
    }
    if(!this.s.cells.includes(0))this.finish(this.count(1)>4,this.status(),100*this.count(1));
  }
  status():string {return '你 '+this.count(1)+'    ·    电脑 '+this.count(2);}
  draw():void {
    const s=this.s;
    s.deck.forEach((v:number,i:number)=>{
      if(v)this.part(-1,46+(i%3)*100,46+Math.floor(i/3)*100,68,68,'',v===1?'chick':'frog',v===1?3:6);
    });
    for(let i=0;i<24;i++){
      const row=i<12;
      const x=30+(row?i%3:(i-12)%4)*100;
      const y=30+(row?Math.floor(i/3):Math.floor((i-12)/4))*100;
      this.part(i,row?x+9:x-23,row?y-23:y+9,row?82:46,row?46:82);
      this.part(-1,row?x+8:x-6,row?y-6:y+8,row?84:12,row?12:84,'','',s.cells[i]===1?12:s.cells[i]?6:1);
    }
    for(let i=0;i<16;i++)this.part(-1,20+i%4*100,20+Math.floor(i/4)*100,20,20,'','',13);
  }
}
