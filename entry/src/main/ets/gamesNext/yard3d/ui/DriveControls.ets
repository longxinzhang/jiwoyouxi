import { YardRect } from '../../oddYard/ui/YardLayout';

function glyph(name:string):string {return 'gamesNext/yard3d/hud/'+name+'.svg';}

@Component
struct PadButton {
  @Prop icon:string;
  @Prop label:string='';
  @Prop diam:number;
  @Prop main:boolean=false;
  @Prop state:number=0;
  @Prop index:number;
  trigger:(index:number,down:boolean)=>void=()=>{};
  private finger:number=-1;
  private lastPress:number=0;
  @State held:boolean=false;

  private release():void {
    if(this.finger<0)return;
    this.held=false;
    this.finger=-1;
    this.lastPress=Date.now();
    this.trigger(this.index,false);
  }
  aboutToDisappear():void {this.release();}
  private touch(e:TouchEvent):void {
    const p=e.changedTouches[0];
    if(e.type===TouchType.Cancel){this.release();return;}
    if(!p)return;
    if(e.type===TouchType.Down&&this.finger<0){
      this.finger=p.id;
      this.held=true;
      this.trigger(this.index,true);
    }else if(e.type===TouchType.Up&&this.finger===p.id)this.release();
  }
  build(){
    Button({type:ButtonType.Circle}){
      Column({space:1}){
        Image($rawfile(glyph(this.icon))).width(this.diam*(this.label?.41:.51)).aspectRatio(1).draggable(false)
        if(this.label){
          Text(this.label).fontSize(this.main?16:13).fontColor(this.main?'#462C14':'#FFF9EA')
            .fontWeight(FontWeight.Bold).maxLines(1).minFontSize(10).maxFontSize(this.main?16:13)
            .textAlign(TextAlign.Center).width('94%').height(this.diam*.272)
        }
      }.width('100%').height('100%').justifyContent(FlexAlign.Center)
    }.size({width:this.diam,height:this.diam}).padding(0)
      .accessibilityText(this.label||(this.index===0?'向左换道':'向右换道'))
      .backgroundColor(this.main?(this.held?'#FBAE34':this.state===2?'#84E6CA':'#FFCF60'):
        this.held?'#E52E987E':'#B4193037')
      .border({width:this.main?2.5:1.5,color:this.main?'#FFF3C4':'#AFFFFBED',radius:this.diam/2})
      .shadow({color:'#4B191C20',radius:7,offsetY:3})
      .scale({x:this.held?.93:1,y:this.held?.93:1})
      .onTouch((e:TouchEvent)=>this.touch(e))
      .onClick(()=>{
        // Keyboard and accessibility activation have no preceding pointer down.
        if(this.finger<0&&Date.now()-this.lastPress>280){
          this.trigger(this.index,true);this.trigger(this.index,false);
        }
      })
  }
}

@Component
export struct Steering {
  @Prop area:YardRect;
  @Prop kart:boolean;
  trigger:(index:number,down:boolean)=>void=()=>{};
  steer:(x:number,y:number)=>void=()=>{};
  @State dx:number=0;
  @State dy:number=0;
  private finger:number=-1;
  private diameter():number {return this.area.width*.94;}
  private reset():void {
    if(this.finger<0)return;
    this.finger=-1;this.dx=0;this.dy=0;this.steer(0,0);
  }
  aboutToDisappear():void {this.reset();}
  private drag(e:TouchEvent):void {
    if(e.type===TouchType.Cancel){this.reset();return;}
    const p=e.changedTouches[0];
    if(!p)return;
    if(e.type===TouchType.Down&&this.finger<0)this.finger=p.id;
    if(p.id!==this.finger)return;
    if(e.type===TouchType.Up){this.reset();return;}
    const r=this.diameter()*.5;
    const x=p.x-r,y=p.y-r;
    const length=Math.sqrt(x*x+y*y);
    const ratio=Math.min(1,r*.64/Math.max(.01,length));
    this.dx=x*ratio;this.dy=y*ratio;
    const force=Math.max(0,Math.min(1,(length/r-.095)/.55))/Math.max(.01,length);
    this.steer(x*force,y*force);
  }
  build(){
    if(this.kart){
      Row({space:10}){
        PadButton({diam:(this.area.width-10)/2,index:0,icon:'left',trigger:this.trigger})
        PadButton({diam:(this.area.width-10)/2,index:4,icon:'right',trigger:this.trigger})
      }.width(this.area.width).height((this.area.width-10)/2)
        .position({x:this.area.x,y:this.area.y+this.area.height*.47})
    }else{
      Stack(){
        Image($rawfile(glyph('stick'))).width('100%').height('100%').draggable(false)
        Row().width('39%').height('39%').backgroundColor('#FFF7DD').border({width:2,color:'#FFFFFF',radius:60})
          .shadow({radius:6,color:'#65202E31',offsetY:3}).translate({x:this.dx,y:this.dy})
      }.width(this.diameter()).height(this.diameter()).borderRadius(this.diameter()/2)
        .position({x:this.area.x,y:this.area.y+this.area.height-this.diameter()})
        .backgroundColor('#96172F34').accessibilityText('拖动控制滚动方向和速度')
        .onTouch((e:TouchEvent)=>this.drag(e))
    }
  }
}

@Component
export struct Pedals {
  @Prop area:YardRect;
  @Prop kart:boolean;
  @Prop moving:boolean;
  @Prop charged:boolean;
  trigger:(index:number,down:boolean)=>void=()=>{};
  private buttonSide():number {return (this.area.width-9)/2.25;}
  build(){
    Stack({alignContent:Alignment.TopStart}){
      PadButton({diam:this.buttonSide(),index:this.kart?1:2,icon:this.kart?'drift':'brake',
        label:this.kart?'漂移':'刹停',trigger:this.trigger})
      PadButton({diam:this.buttonSide(),index:3,icon:this.kart?'brake':'down',label:this.kart?'刹车':'后退',
        trigger:this.trigger}).position({x:0,y:this.area.height-this.buttonSide()})
      PadButton({diam:this.buttonSide()*1.25,index:this.kart?2:1,main:true,
        icon:this.kart?(this.moving?'charge':'start'):'up',
        label:this.kart?(this.moving?'冲刺':'发车'):'前进',state:this.kart&&this.charged&&this.moving?2:0,
        trigger:this.trigger}).position({x:this.buttonSide()+9,y:this.area.height*.31})
    }.width(this.area.width).height(this.area.height)
      .position({x:this.area.x,y:this.area.y})
  }
}
