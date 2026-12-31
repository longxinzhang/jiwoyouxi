import { Play, around, series, clamp } from '../Play';

export class ChangeShop extends Play {
  id: string = 'changeShop';
  help: string = '点面额添加一枚，点上面的已选硬币取回。用最少的枚数找出正确的零钱，再点交付。特制面额不一定适合先拿大钱。';
  setup():void {
    const s=this.s;
    const sets:number[][]=[[1,3,4,10],[1,4,6,11],[1,5,7,12],[1,3,7,10]];
    s.cells=sets[this.rand(sets.length)];
    s.tool=8+this.rand(18);
    const min=[0];
    for(let v=1;v<=s.tool;v++){
      let fewest=v;
      for(const c of s.cells)if(c<=v)fewest=Math.min(fewest,1+min[v-c]);
      min.push(fewest);
    }
    s.phase=min[s.tool];
    s.note='收到 30 枚，售价 '+(30-s.tool)+' 枚。';
  }
  total():number{return this.s.path.reduce((a:number,b:number)=>a+b,0);}
  status():string{return '应找 '+this.s.tool+'   已选 '+this.total()+'   最少 '+this.s.phase+' 枚';}
  buttons():string[]{return ['清空','交付'];}
  mastered():boolean{return this.s.steps===this.s.phase && this.s.undos===0;}
  tap(i:number):void {
    const s=this.s;
    if(i===-2){
      if(this.total()===s.tool&&s.path.length===s.phase)this.finish(true,'只用了 '+s.phase+' 枚硬币。');
      else {s.steps++;this.warn(this.total()!==s.tool?'金额还不对。':'金额正确，还能再少几枚。');}
      return;
    }
    if(i===-1){this.move();s.path=[];return;}
    if(i>=4){this.move();s.path.splice(i-4,1);return;}
    if(s.path.length>=8||this.total()+s.cells[i]>s.tool){this.warn('先点上面的硬币取回几枚。');return;}
    this.move();s.path.push(s.cells[i]);
  }
  draw():void {
    const s=this.s;
    this.part(-1,14,8,332,42,'收到 30  −  售价 '+(30-s.tool)+'  =  '+s.tool,'',4,19);
    this.part(-1,12,57,336,172,'','',1);
    if(!s.path.length)this.part(-1,25,106,310,60,'点下方的硬币来找零','',0,17);
    s.path.forEach((v:number,i:number)=>this.part(i+4,18+i%4*82,62+Math.floor(i/4)*82,76,76,String(v),'+coin',8,23));
    s.cells.forEach((v:number,i:number)=>this.part(i,18+i*82,250,76,84,String(v),'+coin',8,26));
  }
}
