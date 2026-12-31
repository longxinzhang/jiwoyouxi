import { Play, around, series, clamp } from '../Play';

export class OrchardLink extends Play {
  id: string = 'orchardLink';
  help: string = '依次选两件相同的果园物品。连线只能横竖走，最多拐两次，可以绕到棋盘外框。卡住时可点提示。若没有可消的一对，会自动调换两个位置。';
  setup():void {
    const s=this.s;
    s.cells=this.shuffled(series(24).map((i:number)=>i%6+1));
    this.ensure();
  }
  status():string {return '已收 '+this.s.steps+' / 12 对';}
  buttons():string[]{return ['提示一对'];}
  mastered():boolean{return !this.s.tool;}
  slot(i:number):number{return 9+i%6+8*Math.floor(i/6);}
  route(a:number,b:number):number[] {
    const x=this.slot(a);
    const y=this.slot(b);
    for(let k=0;k<14;k++){
      const p=k<8?Math.floor(x/8)*8+k:(k-8)*8+x%8;
      const q=k<8?Math.floor(y/8)*8+k:(k-8)*8+y%8;
      const points=[x,p,q,y];
      let ok=true;
      for(let j=0;j<3&&ok;j++){
        const from=points[j],to=points[j+1];
        const step=(from<to?1:-1)*(from%8===to%8?8:1);
        for(let z=from;z!==to;z+=step){
          if(z===x||z===y||z%8===0||z%8===7||z<8||z>=40)continue;
          if(this.s.cells[(Math.floor(z/8)-1)*6+z%8-1]){ok=false;break;}
        }
      }
      if(ok)return points;
    }
    return [];
  }
  pair():number[] {
    const c=this.s.cells;
    for(let i=0;i<c.length;i++)for(let j=i+1;j<c.length;j++){
      if(c[i]&&c[i]===c[j]&&this.route(i,j).length)return [i,j];
    }
    return [];
  }
  ensure():void {
    if(this.pair().length)return;
    const a=this.s.cells;
    const first=a.findIndex((v:number)=>v!==0);
    if(first<0)return;
    const second=a.findIndex((v:number,k:number)=>!!v&&k!==first&&this.route(first,k).length>0);
    const same=a.indexOf(a[first],first+1);
    if(second<0||same<0)return;
    a[same]=a[second];a[second]=a[first];this.s.note='已换位，有新的组合。';
  }
  tap(i:number):void {
    const s=this.s;
    if(i<0){s.tool++;s.deck=this.pair();s.selected=-1;return;}
    if(!s.cells[i])return;
    s.deck=[];s.values=[];
    const a=s.selected;
    if(a<0||a===i){s.selected=a===i?-1:i;return;}
    const path=this.route(a,i);
    if(s.cells[a]!==s.cells[i]||!path.length){this.warn('无法相连，已改选这一件。');s.selected=i;return;}
    this.move();
    s.values=path;s.cells[a]=0;s.cells[i]=0;s.selected=-1;
    if(s.steps===12)this.finish(true,'果园收拾干净了！',Math.max(200,1200-s.tool*35));
    else this.ensure();
  }
  draw():void {
    const s=this.s;
    const icons=['','+apple','+nut','leaf','flower','cap_three','egg'];
    s.cells.forEach((v:number,i:number)=>{
      if(v)this.part(i,28+i%6*51,72+Math.floor(i/6)*55,48,52,'',icons[v],s.selected===i||s.deck.includes(i)?2:1);
    });
    for(let j=1;j<s.values.length;j++){
      const a=s.values[j-1],b=s.values[j];
      const x=Math.min(a%8,b%8),y=Math.min(Math.floor(a/8),Math.floor(b/8));
      this.part(-1,5+x*49,41+y*55,Math.abs(a%8-b%8)*49+5,Math.floor(Math.abs(a-b)/8)*55+5,'','',12);
    }
  }
}
