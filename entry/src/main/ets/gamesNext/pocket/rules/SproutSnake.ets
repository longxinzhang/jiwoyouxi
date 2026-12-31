import { Play, around, series, clamp } from '../Play';

export class SproutSnake extends Play {
  id: string = 'sproutSnake';
  help: string = '用方向键控制小蛇吃豆子，吃够 10 粒获胜。也能点棋盘确定转向。不能原地掉头，避开围墙和自己的尾巴。';
  realTime:boolean=true;
  period:number=50;
  gesture:boolean=true;
  drag(x:number,y:number,first:boolean):void {
    if(first)this.press(clamp(Math.floor((x-10)/31),0,10)+clamp(Math.floor((y-10)/31),0,10)*11);
  }
  setup():void {
    this.s.path=[60,59,58];
    this.s.tool=1;
    this.s.selected=1;
    this.s.values=[62];
    this.s.note='先点一个方向出发。';
  }
  buttons():string[]{return ['← 左','↑ 上','↓ 下','→ 右'];}
  activeKey():number {return [-1,-11,11,1].indexOf(this.s.selected);}
  status():string{return '吃豆  '+this.s.steps+' / 10';}
  tap(i:number):void {
    const s=this.s;
    const x=i%11-s.path[0]%11;
    const y=Math.floor(i/11)-Math.floor(s.path[0]/11);
    const d=i<0?[-1,-11,11,1][-i-1]:Math.abs(x)>Math.abs(y)?(x>0?1:-1):(y>0?11:-11);
    if(s.tool!==-d){s.selected=d;s.phase=1;}
  }
  motionKey(): number { return this.s.path[0]; }
  tick(dt:number):void {
    const s=this.s;
    s.elapsed+=dt;
    const period=Math.max(.205,.39-s.steps*.012-s.level*.01);
    if(s.elapsed<period)return;
    s.elapsed-=period;
    s.tool=s.selected;
    const to=s.path[0]+s.tool;
    const food=to===s.values[0];
    if(!around(s.path[0],11).includes(to)||s.path.slice(0,food?s.path.length:-1).includes(to)){
      this.finish(false,'小蛇停下来了，吃到 '+s.steps+' 粒豆。',s.score);return;
    }
    if(!food)s.path.pop();
    s.path.unshift(to);
    if(food){
      this.effect='pop';s.steps++;s.score+=100;
      const free=series(121).filter((p:number)=>!s.path.includes(p));
      s.values[0]=free[this.rand(free.length)];
      if(s.steps===10)this.finish(true,'豆苗小蛇吃饱了。',s.score);
    }
  }
  draw():void {
    const s=this.s;
    this.part(-1,9,9,342,342,'','+snakeField',4);
    const bean=s.values[0];
    this.part(-1,10+bean%11*31,10+Math.floor(bean/11)*31,30,30,'','+bean');
    for(let k=s.path.length-1;k>=0;k--){
      const i=s.path[k];
      const angle=s.tool===1?0:s.tool===11?90:s.tool===-1?180:270;
      this.part(i,9+i%11*31,9+Math.floor(i/11)*31,32,32,'',
        k===0?'+snakeFace':'+snakeScale',0,18,k===0?angle:0);
    }
  }
}
