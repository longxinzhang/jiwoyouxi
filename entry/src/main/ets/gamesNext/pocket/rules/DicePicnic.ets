import { Play, around, series, clamp } from '../Play';

export class DicePicnic extends Play {
  id: string = 'dicePicnic';
  help: string = '每轮点骰子保留，再掷剩余的，最多重掷两次。点一张订单交付右侧的点数。每单一次，凑齐 36 点成功。相同点数每两颗算一对。';
  allowUndo:boolean=false;
  setup():void {
    this.s.deck=new Array<number>(5).fill(-1);
    this.roll();
  }
  roll():void {
    const s=this.s;
    s.cells=series(5).map((k:number)=>s.path.includes(k)?s.cells[k]:this.rand(6)+1);
    this.effect='move';
  }
  value(k:number):number {
    const a=this.s.cells;
    if(k===4)return a.reduce((v:number,n:number)=>v+n,0);
    if(k===3)return series(6,1).reduce((v:number,d:number)=>v+Math.floor(a.filter((n:number)=>n===d).length/2)*8,0);
    return a.filter((v:number)=>k===2?v>=5:v%2===k).reduce((v:number,n:number)=>v+n,0);
  }
  status():string {return '野餐 '+this.s.tool+' / 36 点    可重掷 '+(2-this.s.phase)+' 次';}
  buttons():string[]{return ['重掷未选骰','全部放开'];}
  mastered():boolean{return this.s.tool>=45;}
  tap(i:number):void {
    const s=this.s;
    if(i===-2){s.path=[];return;}
    if(i===-1){
      if(s.phase>=2||s.path.length===5){this.warn('请交付订单或放开骰子。');return;}
      s.phase++;this.roll();return;
    }
    if(i<5){
      const j=s.path.indexOf(i);
      if(j<0)s.path.push(i);else s.path.splice(j,1);return;
    }
    const k=i-5;
    if(s.deck[k]>=0){this.warn('这张订单已经完成。');return;}
    this.move();s.deck[k]=this.value(k);s.tool+=s.deck[k];
    s.phase=0;s.path=[];
    if(s.steps===5)this.finish(s.tool>=36,'五份订单共收获 '+s.tool+' 点。',s.tool*20);
    else this.roll();
  }
  draw():void {
    const s=this.s;
    s.cells.forEach((v:number,i:number)=>this.part(i,12+i*68,11,63,68,'','+die'+v,s.path.includes(i)?2:0));
    const titles=['双数合计','单数合计','五和六合计','每对八点','全部合计'];
    for(let k=0;k<5;k++)this.part(k+5,14,88+k*52,332,47,
      titles[k]+'     '+(s.deck[k]<0?'可收 '+this.value(k):'已收 '+s.deck[k]),'',s.deck[k]<0?1:3,18);
  }
}
