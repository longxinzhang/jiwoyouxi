import { Play, around, series, clamp } from '../Play';

export class BambooLift extends Play {
  id: string = 'bambooLift';
  help: string = '点开始，横梁会左右移动。点画面落梁，只有和上层重合的部分能留下。靠得很准可以保住整块并加分。盖满十二层过关，落空就结束。';
  realTime: boolean=true;
  scene: string='0';
  setup():void {
    this.s.cells=[98,164];
    this.s.values=[14,1];
  }
  buttons():string[]{return [this.s.phase?'落梁':'开始搭楼'];}
  status():string{return '竹楼  '+this.s.steps+' / 12 层';}
  tick(dt:number):void {
    const s=this.s;
    const end=351-s.cells[s.cells.length-1];
    const x=s.values[0]+s.values[1]*dt*(95+9*s.steps+Math.min(50,5*s.level));
    if(x<9||x>end)s.values[1]*=-1;
    s.values[0]=clamp(x,9,end);
  }
  tap(_i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;return;}
    const last=s.cells[s.cells.length-2];
    const w=s.cells[s.cells.length-1];
    const distance=Math.abs(s.values[0]-last);
    const perfect=distance<6;
    const remain=perfect?w:w-distance;
    if(remain<4){this.finish(false,'横梁落空，已搭 '+s.steps+' 层。',s.score);return;}
    this.move();
    s.cells.push(perfect?last:Math.max(last,s.values[0]),remain);
    s.score+=perfect?160:100;
    s.values=s.steps%2 ? [351-remain,-1]:[9,1];
    s.note=perfect?'严丝合缝，额外加 60 分。':'横梁还剩 '+Math.floor(100*remain/164)+'% 宽。';
    if(s.steps===12)this.finish(true,'竹楼封顶！',s.score);
  }
  draw():void {
    const s=this.s;
    this.part(0,0,0,360,360);
    for(let k=0;k<=s.steps;k++){
      const x=s.cells[k*2];
      const w=s.cells[k*2+1];
      const y=314-k*21;
      this.part(-1,x,y,w,20,'','',k%2?9:12);
      for(let j=17;j<w-8;j+=32)this.part(-1,x+j,y,4,20,'','',13);
    }
    const w=s.cells[s.cells.length-1];
    const y=289-s.steps*21;
    this.part(-1,s.values[0],y,w,20,'','',8);
    this.part(-1,s.values[0]+w/2-19,y-37,38,38,'','chick');
  }
}
