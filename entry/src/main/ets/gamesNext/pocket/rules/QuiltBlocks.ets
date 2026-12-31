import { Play, around, series, clamp } from '../Play';

export class QuiltBlocks extends Play {
  id: string = 'quiltBlocks';
  help: string = '先点下方的布块，再点棋盘上的金色格放下。布块从金色格向右、向下延展。填满一整行或一整列就消除，累计清六行或列即胜。没有位置时可换片。';
  shapes:number[][]=[[0],[0,1],[0,6],[0,1,2],[0,6,12],[0,1,6],[0,1,6,7],[0,6,7],[0,1,7]];
  setup():void {
    const s=this.s;
    s.cells=new Array<number>(36).fill(0);s.selected=0;s.deck=[3,2,5];
    for(let i=0;i<3;i++)s.cells[30+i]=9;
    for(let i=0;i<5;i++)s.cells[5+i*6]=7;
  }
  buttons():string[]{return ['换一组布片'];}
  status():string{return '清行 '+this.s.tool+' / 6    放置 '+this.s.steps+' 次';}
  mastered():boolean{return this.s.phase>=2;}
  fits(i:number,kind:number):boolean {
    return this.shapes[kind].every((x:number)=>i%6+x%6<6&&i+x<36&&!this.s.cells[i+x]);
  }
  tap(i:number):void {
    const s=this.s;
    if(i<0){this.move();s.deck=[this.rand(9),this.rand(9),this.rand(3)];return;}
    if(i>=36){s.selected=i-36;return;}
    const kind=s.deck[s.selected];
    if(!this.fits(i,kind)){this.warn('选金色格作为布片起点。');return;}
    this.move();
    for(const x of this.shapes[kind])s.cells[i+x]=6+kind%6;
    const clear:number[]=[];
    let lines=0;
    for(let k=0;k<12;k++){
      const line=series(6).map((n:number)=>k<6?k*6+n:k-6+n*6);
      if(line.every((index:number)=>s.cells[index]>0)){clear.push(...line);lines++;}
    }
    clear.forEach((n:number)=>{s.cells[n]=0;});
    if(lines){s.tool+=lines;this.effect='pop';s.note='清掉 '+lines+' 行或列。';}
    s.phase=Math.max(s.phase,lines);
    s.deck[s.selected]=this.rand(this.shapes.length);
    if(s.tool>=6)this.finish(true,'小地毯织好了。',Math.max(100,s.tool*200-10*s.steps));
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((v:number,i:number)=>this.part(i,50+i%6*44,6+Math.floor(i/6)*44,41,41,
      v?'':this.fits(i,s.deck[s.selected])?'·':'','',v|| (this.fits(i,s.deck[s.selected])?8:1),20));
    s.deck.forEach((kind:number,j:number)=>{
      this.part(36+j,12+j*114,276,106,76,'','',s.selected===j?2:1);
      const shape=this.shapes[kind];
      const w=Math.max(...shape.map((p:number)=>p%6))+1;
      const h=Math.floor(Math.max(...shape)/6)+1;
      for(const p of shape)this.part(-1,65+j*114-w*11+p%6*22,314-h*11+Math.floor(p/6)*22,20,20,'','',6+kind%6);
    });
  }
}
