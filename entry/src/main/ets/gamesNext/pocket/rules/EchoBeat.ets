import { Play, around, series, clamp } from '../Play';

export class EchoBeat extends Play {
  id: string = 'echoBeat';
  help: string = '点播放，先听鼓点、看金色边框。等提示轮到你后，按原顺序敲鼓。每轮加一拍，过五轮即胜。可免费重听本轮，三次敲错就结束。';
  realTime:boolean=true;
  period:number=70;
  setup():void {
    this.s.deck=[this.rand(4),this.rand(4),this.rand(4)];
    this.s.tool=3;
    this.s.selected=-1;
  }
  buttons():string[]{return [this.s.phase?'重听这一轮':'播放鼓点'];}
  status():string {return '第 '+Math.min(5,this.s.steps+1)+' 轮    机会 '+this.s.tool+'    共 '+this.s.deck.length+' 拍';}
  playing():boolean{return this.s.phase===1&&!this.s.end;}
  preview():void {
    const s=this.s;
    s.phase=1;s.elapsed=0;s.selected=-1;s.path=[];s.note='先看清亮起的鼓。';
  }
  motionKey(): number { return this.s.selected + 2; }
  tick(dt:number):void {
    const s=this.s;
    s.elapsed+=dt;
    const beat=Math.floor(s.elapsed/.76);
    if(beat>=s.deck.length){s.phase=2;s.selected=-1;s.note='轮到你了。';return;}
    const i=s.elapsed% .76<.5?s.deck[beat]:-1;
    if(i!==s.selected && i>=0)this.effect='drum'+i;
    s.selected=i;
  }
  tap(i:number):void {
    const s=this.s;
    if(i<0||!s.phase){this.preview();return;}
    if(s.phase===1){s.note='再等一等，鼓点还没播完。';return;}
    if(i!==s.deck[s.path.length]){
      s.tool--;
      if(!s.tool)this.finish(false,'这次记住了 '+s.steps+' 轮。',s.score);
      else {this.preview();this.warn('顺序不对，再听一次。');}
      return;
    }
    s.path.push(i);s.selected=i;this.effect='drum'+i;
    s.note='跟上了 '+s.path.length+' / '+s.deck.length+' 拍。';
    if(s.path.length===s.deck.length){
      s.steps++;s.score+=s.steps*100;
      if(s.steps>=5)this.finish(true,'演奏完成。',s.score);
      else {s.deck.push(this.rand(4));this.preview();}
    }
  }
  draw():void {
    const s=this.s;
    for(let i=0;i<4;i++){
      const x=20+i%2*164;
      const y=20+Math.floor(i/2)*158;
      this.part(i,x,y,151,144,'','',s.selected===i?2:1);
      this.part(-1,x+17,y+12,117,117,'','+drum'+i);
      this.part(-1,x+51,y+32,49,35,['咚','哒','嘭','嗒'][i],'',8,22);
    }
    for(let k=0;k<s.deck.length;k++)this.part(-1,180-19*s.deck.length+38*k,332,31,12,'','',
      k<s.path.length?3:s.phase===1&&k===Math.floor(s.elapsed/.76)?2:1);
  }
}
