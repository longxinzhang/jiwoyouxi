import { Play, around, series, clamp } from '../Play';

export class InkMatch extends Play {
  id: string = 'inkMatch';
  help: string = '听从题目上方的指令。看字义就选写出来的颜色，看底色就忽略汉字，选相同色块。色块上的图形也能帮助辨认。三十秒内答对 16 题，答错扣一秒。';
  realTime:boolean=true;
  period:number=100;
  setup():void {this.s.values=[0,1];this.s.tool=1;this.s.note='点开始后，根据指令选色。';}
  buttons():string[]{return this.s.phase ? [] : ['开始快判'];}
  deal():void {
    const s=this.s;
    s.tool=this.rand(2);
    s.values=this.shuffled([0,1,2,3]).slice(0,2);
  }
  status():string{return '正确 '+this.s.steps+' / 16    '+Math.ceil(30-this.s.elapsed)+' 秒';}
  motionKey(): number { return Math.ceil(30 - this.s.elapsed); }
  tick(dt:number):void {
    const s=this.s;
    s.elapsed=Math.min(30,s.elapsed+dt);
    if(s.elapsed>=30)this.finish(false,'时间到，答对 '+s.steps+' 题。',s.score);
  }
  tap(i:number):void {
    const s=this.s;
    if(!s.phase){s.phase=1;this.deal();return;}
    if(i===s.values[s.tool]){
      s.steps++;s.score+=80;this.effect='pop';
      if(s.steps===16){this.finish(true,'全部答完，反应真快！',s.score+Math.floor((30-s.elapsed)*15));return;}
    } else {
      this.warn('再看上方的指令，扣一秒。');this.tick(1);
      if(s.end)return;
    }
    this.deal();
  }
  draw():void {
    const s=this.s;
    const names=['红','蓝','黄','绿'];
    const marks=['●','▲','◆','■'];
    const color=s.values[1];
    this.part(-1,62,17,236,45,s.tool?'看底色':'看字义','',s.tool?12:13,23);
    this.part(-1,64,80,232,104,names[s.values[0]],'',6+color,52);
    this.part(-1,237,97,48,60,marks[color],'',6+color,19);
    names.forEach((v:string,i:number)=>this.part(i,21+i%2*164,204+Math.floor(i/2)*70,154,62,marks[i]+'  '+v,'',6+i,24));
  }
}
