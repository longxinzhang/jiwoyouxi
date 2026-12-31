import { Scene } from '../Scene';
import { Studio } from '../Studio';

const FOODS:string[]=['鸡蛋','饭团','鲜鱼'];
const READY:number[]=[1.42,2.04,2.61];
const DISHES:string[]=['太阳蛋','烤饭团','香煎鱼','蛋包饭','鲜鱼饭','双黄蛋','渔家双拼','田园拼盘','海风便当','招牌盖饭'];
const RECIPES:number[][]=[[0],[1],[2],[1,0],[2,1],[0,0],[0,2],[0,1,0],[1,2,0],[2,0,1]];
const SHIFTS:number[][]=[
  [0,1,2],[1,0,3,5],[0,2,4,6],[3,4,5,7],[6,1,3,4,8],
  [2,5,8,3,9],[4,0,7,3,6,8],[9,6,5,7,8,4],[7,8,9,2,3,4,5]
];
const GLAZE:number[]=[0x68B9A0,0xEA956E,0xF6C154,0x819FCA,0xD37A6E];

export class Bistro extends Studio {
  id:string='nightBistro';
  names:string[]=['今晚开张','米香小馆','港口晚风','双人夜宵','深巷食客','雨夜招牌','星空露台','长街灯会','满座之夜'];
  help:string='按订单从左到右选择食材，点食材盘或底部按钮都可以。火候条变绿就点起锅，装齐后点上菜。绿条前半段起锅可拿额外小费，连续准时上菜可以增加连单奖励。过火只损失锅里的食材，已装盘的还在。也可以直接点锅起锅、点盘上菜。第一份食材下锅才开始倒计时。';
  private aspect:number=1;
  private span:number=5;
  private rackY:number=0;
  private rackZ:number=0;
  // Orthographic hit test in the same camera frame used to draw the kitchen.
  touch(x:number,y:number,dx:number,dy:number,event:number):void {
    if(event!==2||Math.abs(dx)+Math.abs(dy)>.049||this.s.end)return;
    const wx=(x-.5)*this.span*this.aspect,wy=(.5-y)*this.span;
    const target=(this.rackY+.12-1.8)*.918-(this.rackZ-.25)*.397;
    if(Math.abs(wy-target)<.44){
      const i=Math.round(wx/1.48)+1;
      if(i>=0&&i<3&&Math.abs(wx-(i-1)*1.48)<.71)this.action(i===2?3:i);
    }else if(Math.abs(wy+.91)<.54&&Math.abs(wx)<2.06)this.action(wx<0?2:4);
  }
  private get index():number {return this.s.objects[Math.min(this.s.moves,this.s.objects.length-1)];}
  private get recipe():number[] {return RECIPES[this.index];}
  private get window():number{return 2.23-.12*this.stage;}
  private hot():boolean {return this.s.selected>=0&&this.s.state[1]>=READY[this.s.selected];}
  prepare():void {
    const s=this.s;
    s.objects=SHIFTS[this.stage].slice();
    let seconds=9;
    for(const dish of s.objects){
      for(const food of RECIPES[dish])seconds+=READY[food]+3.06-this.stage*.18;
      seconds+=2.6;
    }
    // time left, pan timer, plate count, tips, combo, scorched food, service
    // animation, feedback lifetime and perfect servings.
    s.state=[Math.ceil(seconds),0,0,0,0,0,0,0,0];
    s.selected=-1;
    this.prompt();
  }
  protected validSnapshot():boolean {
    const s=this.s,a=s.state;
    return s.objects.every((numberId:number,i:number)=>numberId===SHIFTS[this.stage][i])&&
      s.phase<=1&&s.selected>=-1&&s.selected<=2&&s.moves<=s.objects.length&&a[0]>=0&&
      Number.isInteger(a[2])&&a[2]>=0&&a[2]<=this.recipe.length&&Number.isInteger(a[4])&&a[4]>=0&&
      (s.selected===-1||this.recipe[a[2]]===s.selected);
  }
  labels():string[]{return ['鸡蛋','饭团','起锅','鲜鱼','上菜'];}
  status():string {
    const s=this.s,a=s.state;
    return '订单 '+Math.min(s.moves+1,s.objects.length)+'/'+s.objects.length+'  ·  '+Math.ceil(a[0])+' 秒  ·  连单 '+a[4];
  }
  ribbon():string {
    const s=this.s,a=s.state;
    return DISHES[this.index]+'   '+this.recipe.map((v:number,i:number)=>
      (i<a[2]?'✓':'')+FOODS[v]).join(' → ');
  }
  meter():number {
    const s=this.s;
    if(s.selected<0)return s.state[2]===this.recipe.length?1:0;
    return this.hot()?1-(s.state[1]-READY[s.selected])/this.window:s.state[1]/READY[s.selected];
  }
  meterColor():string {return this.hot()||this.s.state[2]===this.recipe.length?'#51ED88':'#FFBE49';}
  private tell(text:string,time:number=.94):void {
    this.s.note=text;this.s.state[7]=time;
  }
  private prompt():void {
    const s=this.s,a=s.state;
    if(s.end||a[7]>0)return;
    if(s.selected>=0){
      const remaining=READY[s.selected]-a[1];
      s.note=this.hot()?'现在起锅！还剩 '+(remaining+this.window).toFixed(1)+' 秒':
        FOODS[s.selected]+'加热中，'+remaining.toFixed(1)+' 秒后起锅。';
    }else if(a[2]===this.recipe.length)s.note='装盘完成，点上菜。';
    else s.note='点'+FOODS[this.recipe[a[2]]]+'下锅，火候条变绿后点起锅。';
  }
  action(i:number):void {
    const s=this.s,a=s.state;
    if(s.end)return;
    if(i===4){
      if(a[2]!==this.recipe.length){this.tell('还有食材没装盘，按订单顺序制作。',.55);return;}
      s.moves++;
      a[4]++;a[3]+=80+20*a[4];a[2]=0;a[6]=.77;this.cue='star';
      if(s.moves===s.objects.length){
        this.end(true,'完成 '+s.moves+' 单 · 完美火候 '+a[8]+' 次',a[3]+a[0]*3,a[5]===0);return;
      }
      this.tell('第 '+s.moves+' 单上桌！连单奖励 +'+a[4]*20,.68);return;
    }
    if(i===2){
      if(s.selected===-1){this.tell('先按订单挑一份食材。');return;}
      if(!this.hot()){this.tell('还没熟，等火候条变绿。',.3);return;}
      const perfect=a[1]-READY[s.selected]<this.window*.5;
      if(perfect)a[8]++;
      a[2]++;a[3]+=perfect?95:60;a[1]=0;a[7]=0;
      s.selected=-1;this.cue='star';this.prompt();
      if(perfect)this.tell('火候正好！小费 +35，'+(a[2]===this.recipe.length?'请上菜。':'再放'+FOODS[this.recipe[a[2]]]+'。'),.86);
      return;
    }
    if(s.selected>=0){this.prompt();return;}
    if(a[2]===this.recipe.length){this.tell('菜已经装好了，可以上菜。');return;}
    const food=i===3?2:i;
    if(food!==this.recipe[a[2]]){this.tell('下一份要放'+FOODS[this.recipe[a[2]]]+'，看上方订单。');return;}
    a[7]=0;a[1]=0;s.selected=food;s.phase=1;this.cue='hit';this.prompt();
  }
  step(dt:number):void {
    const s=this.s,a=s.state;
    a[0]=Math.max(0,a[0]-dt);a[6]=Math.max(0,a[6]-dt);a[7]=Math.max(0,a[7]-dt);
    if(a[0]<=0){this.end(false,'打烊了，完成 '+s.moves+'/'+s.objects.length+' 单。',a[3],false);return;}
    if(s.selected>=0){
      a[1]+=dt;
      if(this.hot()&&a[1]-dt<READY[s.selected]){this.cue='star';a[7]=0;}
      if(a[1]>=READY[s.selected]+this.window){
        s.selected=-1;a[1]=0;a[4]=0;a[5]++;this.cue='miss';
        this.tell('有点焦了，重新放'+FOODS[this.recipe[a[2]]]+'。');
      }
    }
    this.prompt();
  }
  private food(g:Scene,kind:number,x:number,y:number,z:number,r:number,cooked:boolean):void {
    if(kind===0){
      g.part(5,x,y+.046*r,z,.413*r,.069*r,.398*r,cooked?0xFFF9EA:0xF5DEAC);
      g.part(5,x-.073*r,y+.051*r,z+.086*r,.392*r,.069*r,.371*r,0xFFF9E6);
      g.part(0,x,y+.136*r,z,.209*r,.15*r,.214*r,cooked?0xFFA41B:0xF7BD42);
    }else if(kind===1){
      g.part(1,x,y+.172*r,z,.338*r,.21*r,.285*r,cooked?0xF3BE76:0xFFFFF1);
      g.part(1,x,y+.143*r,z+.035*r,.136*r,.153*r,.27*r,0x314E4A);
      g.ball(x,y+.381*r,z,.072*r,0xD6513C);
    }else{
      g.part(0,x,y+.132*r,z,.416*r,.142*r,.246*r,cooked?0xF3A451:0x759BA5);
      g.part(3,x+.434*r,y+.128*r,z,.185*r,.157*r,.18*r,cooked?0xD57C39:0x42767F,0,0,0,1.57);
      g.ball(x-.26*r,y+.236*r,z,.043*r,0x2D2832);
      for(let i=0;i<3;i++)g.box(x+(.1*i-.064)*r,y+.269*r,z,.017*r,.015*r,.103*r,0xFBD781,-.43);
    }
  }
  private room(g:Scene):void {
    const c=GLAZE[this.stage%GLAZE.length];
    const wood=g.dark?0x794441:0xAA5C3E;
    g.box(0,-.3,0,13,.29,10,0x884D3F,0,7);
    g.box(0,2.44,-2.25,16,8.1,.15,g.dark?0x443856:0xDA915F,0,5);
    for(let i=-5;i<=5;i++){
      g.box(i*.86,4.8+.076*Math.cos(i*1.57),-1.62,.407,.644,.093,
        i%2===0?0xE88252:0xD25A46,0,2);
      g.part(2,i*.86,4.52+.076*Math.cos(i*1.57),-1.512,.134,.029,.134,0xFFE9AE,0,0,1.57);
    }
    g.box(0,2.62,-2.02,2.08,1.34,.076,wood);
    g.box(0,2.66,-1.908,1.94,1.18,.063,0x343E63);
    g.ball(1.02,3.15,-1.82,.273,0xFFD998);
    for(let i=0;i<21;i++){
      const x=-1.67+i*.169;
      g.ball(x,2.96+.54*Math.sin(i*2.7),-1.82,.024+.009*Math.sin(g.time+i),0xFFF8CF);
      g.box(x,1.75+.135*Math.sin(i*1.37),-1.81,.11,.35+.135*Math.sin(i*1.37),.071,0x283951);
    }
    for(const side of [-1,1]){
      g.box(side*1.44,2.63,-1.763,.048,1.2,.051,wood);
      g.box(side*2.98,1.34,-1.14,1.21,.108,.33,wood,0,5);
      g.box(side*2.98,2.15,-1.14,1.21,.108,.33,wood,0,5);
      for(let i=0;i<4;i++){
        const x=side*(2.23+i*.395),color=GLAZE[(i+this.stage)%5];
        g.part(2,x,1.646,-1.15,.174,.213,.178,color);
        g.part(2,x,1.84,-1.15,.18,.052,.18,0xFFCC79);
        g.part(2,x,2.5,-1.15,.123,.237,.12,0x697A4D);
        g.part(2,x,2.79,-1.15,.059,.096,.056,0xDF945F);
      }
      const x=side*1.912;
      g.part(2,x,4.52,-.33,.021,1.51,.021,0x462C2A);
      g.part(0,x,3.14,-.33,.32,.442,.312,this.stage%2===1?0xFE6B39:0xFBC351,3);
      for(const f of [-1,1])g.part(2,x,3.14+.403*f,-.33,.188,.068,.188,0x693530);
      g.part(2,x,2.513,-.33,.04,.168,.041,c);
      for(let k=0;k<this.stage%5;k++)g.star(side*(.62+.28*k),3.88,-.56,.112);
    }
    g.box(0,.52,1.44,9,.54,1.18,c,0,7);
    g.box(0,1.035,1.44,9,.112,1.25,0x9E5538,0,5);
    g.box(0,1.146,1.44,9,.047,1.248,0xE2995D,0,5);
    for(let i=0;i<21;i++)g.box(i*.59-5.9,1.197,1.43,.288,.011,1.18,0xF5B573,0,5);
  }
  draw(g:Scene):void {
    const s=this.s,a=s.state;
    this.aspect=g.aspect;this.span=Math.max(5.12,5.36/g.aspect);
    this.rackZ=3.15;
    this.rackY=this.span>7?.36:.823;
    g.camera(0,5.41,8.6,0,1.8,.25,-this.span,0x565876);
    this.room(g);
    const service=a[6]>0;
    g.box(0,this.rackY-.096,this.rackZ,3.22,.087,.591,0xA15738,0,5);
    for(let j=0;j<3;j++){
      const x=(j-1)*1.48;
      const active=s.selected<0&&a[2]<this.recipe.length&&this.recipe[a[2]]===j;
      g.part(2,x,this.rackY+.043,this.rackZ,.607,.057,.472,active?0xFFD14D:0x8EC4B3);
      g.part(2,x,this.rackY+.087,this.rackZ,.527,.044,.406,0xFFF0DB);
      this.food(g,j,x,this.rackY+.142,this.rackZ,.85,false);
      if(active)g.part(4,x,this.rackY+.135,this.rackZ,.66,.304,.511,0xFFCB48,3);
    }
    const busy=s.selected>=0;
    g.bird(0,.625,-.102,1.01,service?.3:-.17,service?5:7,busy?Math.sin(g.time*7):Math.cos(g.time*2)*.29);
    const panX=-1.09,panZ=1.48;
    g.shadow(panX,1.22,panZ,1.1,1.05);
    g.box(panX,1.29,panZ,.85,.085,.79,0x44645F);
    g.part(2,panX,1.419,panZ,.643,.041,.643,busy?0xFF862E:0x3C3231,busy?3:0);
    g.part(2,panX,1.53,panZ,.728,.076,.728,0x3B3D4B);
    g.part(4,panX,1.64,panZ,.76,.66,.76,this.hot()?0x4CF58A:0x5D5860);
    g.box(panX-.84,1.611,panZ+.31,.462,.066,.102,0x794232,.36,5);
    if(busy){
      this.food(g,s.selected,panX,1.61,panZ,1.22,this.hot());
      if(this.hot())for(let j=0;j<4;j++){
        const rise=(g.time*1.18+j*.34)%1;
        g.part(5,panX+.24*Math.sin(j*2+rise),2.03+.56*rise,panZ,.079*(1-rise),.136*(1-rise),.07,0xFFFADC);
      }
    }
    g.shadow(1.11,1.219,panZ,.99);
    g.part(2,1.11,1.283,panZ,.948,.06,.91,0xFFFBEB);
    g.part(4,1.11,1.353,panZ,.964,.48,.925,0x7DC4B3);
    for(let i=0;i<a[2];i++){
      this.food(g,this.recipe[i],1.11+(this.recipe.length===1?0:i===0?-.355:i===1?.35:0),
        1.355,panZ+(i===2?.39:this.recipe.length>2?-.213:0),this.recipe.length===1?1.28:.77,true);
    }
    for(let i=0;i<Math.min(5,a[4]);i++)g.star(-.95+i*.48,.925,2.65,.12);
  }
}
