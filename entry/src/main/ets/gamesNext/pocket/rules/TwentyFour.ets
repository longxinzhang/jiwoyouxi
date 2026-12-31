import { Play, around, series, clamp } from '../Play';

export class TwentyFour extends Play {
  id: string = 'twentyFour';
  help: string = '依次点第一张牌、运算符、第二张牌，两张会合成一张。四张牌都要用到，减法和除法注意先后，除法只接受整数结果。算错可以撤销。';
  setup():void {
    const s=this.s;
    const pool:number[][]=[
      [1,2,3,4],[2,3,4,5],[2,2,2,3],[1,5,6,7],[2,3,6,8],[1,3,5,6],
      [4,4,7,9],[2,4,7,8],[1,3,4,8],[1,4,4,5],[2,5,5,7],[4,6,6,8]
    ];
    s.cells=this.shuffled(pool[this.rand(pool.length)]);
    s.deck=[1,1,1,1];
  }
  buttons():string[] { return ['＋','−','×','÷']; }
  activeKey():number { return this.s.tool-1; }
  status():string { return '目标 24     剩余 '+this.s.deck.filter((v:number)=>v>0).length+' 张'; }
  tap(i:number):void {
    const s=this.s;
    if(i<0){
      if(s.selected<0){this.warn('先选一张牌。');return;}
      s.tool=-i;return;
    }
    if(!s.deck[i])return;
    if(s.selected===i){s.selected=-1;s.tool=0;return;}
    if(!s.tool || s.selected<0){s.selected=i;return;}
    const j=s.selected;
    const a=s.cells[j];
    const b=s.cells[i];
    if(s.tool===4 && (!b || a%b!==0)){this.warn('这两张不能整除。');return;}
    this.move();
    const result=s.tool===1?a+b:s.tool===2?a-b:s.tool===3?a*b:a/b;
    s.path.push(a,s.tool,b,result);
    s.cells[i]=result;
    s.deck[j]=0;
    s.selected=-1;
    s.tool=0;
    if(s.steps===3)this.finish(result===24,'最后算到了 '+result+'。',result===24?1000:0);
  }
  draw():void {
    const s=this.s;
    for(let i=0;i<4;i++){
      this.part(i,40+(i%2)*146,14+Math.floor(i/2)*110,134,102,s.deck[i]?String(s.cells[i]):'',
        '',!s.deck[i]?4:s.selected===i?2:1,44);
    }
    for(let k=0;k<s.steps;k++){
      const j=k*4;
      this.part(-1,32,237+k*36,296,31,
        s.path[j]+'  '+this.buttons()[s.path[j+1]-1]+'  '+s.path[j+2]+'  =  '+s.path[j+3],'',1,18);
    }
    if(!s.steps)this.part(-1,32,254,296,58,'用四张牌算出 24','',0,21);
  }
}
