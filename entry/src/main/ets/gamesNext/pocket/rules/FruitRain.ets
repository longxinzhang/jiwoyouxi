import { Play, around, series, clamp } from '../Play';

export class FruitRain extends Play {
  id: string = 'fruitRain';
  help: string = '在画面上左右拖动，让篮子接住 12 颗苹果。漏掉苹果或接到石头都会少一次机会。点击任意位置也能移动篮子。';
  realTime:boolean=true;
  scene:string='0';
  gesture:boolean=true;
  setup():void { this.s.values=[180,95,32,1]; this.s.tool=3; }
  buttons():string[]{return this.s.phase?['往左','往右']:['开始采果'];}
  status():string{return '果子 '+this.s.steps+' / 12   机会 '+this.s.tool;}
  tap(i:number):void {
    if(!this.s.phase){this.s.phase=1;return;}
    this.drag(this.s.values[0]+(i===-1?-52:52),0,true);
  }
  drag(x:number,_y:number,_first:boolean):void {
    this.s.phase=1;
    this.s.values[0]=clamp(x,48,312);
  }
  tick(dt:number):void {
    const s=this.s;
    const a=s.values;
    a[2]+=dt*(148+7*s.steps+Math.min(65,s.level*5));
    if(a[2]<275)return;
    const caught=Math.abs(a[0]-a[1])<=43;
    if(caught && a[3]){
      s.steps++;s.score+=100;this.effect='pop';
    } else if(caught || a[3]){
      this.warn(caught?'石头压坏了篮子。':'一颗苹果落地了。');s.tool--;
    }
    if(!s.tool || s.steps===12){this.finish(s.tool>0,'收获 '+s.steps+' 颗苹果。',s.score);return;}
    a[1]=30+this.rand(301);
    a[2]=0;
    a[3]=this.rand(4)>0?1:0;
  }
  draw():void {
    const a=this.s.values;
    this.part(-1,a[1]-22,a[2]-22,44,44,'',a[3]?'+apple':'pebble');
    this.part(-1,a[0]-50,246,100,100,'','+basket');
  }
}
