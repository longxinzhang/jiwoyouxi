import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { AchievementEvent, AchievementState } from '../../shell/AchievementModule';
import { moduleById, gameLogoPath } from '../../shell/GameRegistry';
import { P } from '../oddYard/ui/Palette';
import { Steering, Pedals } from './ui/DriveControls';
import { FullScreen } from './platform/FullScreen';
import { YardButton } from '../oddYard/ui/Buttons';
import { YardCrease, YardInsets } from '../oddYard/ui/YardLayout';
import { YardWindow } from '../oddYard/platform/YardWindow';
import { PlayStore } from '../pocket/platform/PlayStore';
import { PocketMedals } from '../pocket/ui/PocketMedals';
import { Scene, NativeStage } from './Scene';
import { Studio } from './Studio';
import { makeStudio } from './Games';
import { studioLayout, StudioLayout } from './ui/Layout';
import { Pulse } from './platform/Pulse';
import { Soundtrack } from './platform/Soundtrack';

@Component
export struct StudioPage {
  @Prop gameId:string;
  @Prop @Watch('appearance') dark:boolean=false;
  @Prop @Watch('mix') soundEnabled:boolean=true;
  @Prop @Watch('back') exitRequest:number=0;
  @Prop collection:AchievementState;
  @Prop best:number=0;
  exitToHub:()=>void=()=>{};
  updateSound:(v:boolean)=>void=()=>{};
  recordScore:(score:number)=>void=()=>{};
  report:(event:AchievementEvent)=>Promise<boolean>=async()=>false;
  private game:Studio=makeStudio('chickGolf');
  private context:common.Context | undefined;
  private scene:Scene=new Scene();
  private nativeStage:NativeStage | undefined;
  private clock:Pulse=new Pulse();
  private audio:Soundtrack=new Soundtrack();
  private observer:YardWindow=new YardWindow();
  private fullScreen:FullScreen=new FullScreen();
  private noteUntil:number=0;
  @State hintVisible:boolean=true;
  @State charged:boolean=false;
  @State moving:boolean=false;
  private insets:YardInsets={top:26,bottom:18,left:0,right:0};
  private bands:YardCrease[]=[];
  private w:number=390;
  private h:number=844;
  private disposed:boolean=false;
  private ready:boolean=false;
  private guest:boolean=false;
  private t:number=0;
  private sinceDraw:number=0;
  private sinceSave:number=0;
  private raf:number=0;
  private slow:number=0;
  private touchId:number=-1;
  private startX:number=0;
  private startY:number=0;
  private modelAngle:number=.35;
  private lastAngle:number=0;
  private request:number=0;
  @State layout:StudioLayout=studioLayout(390,844,this.insets,[],false);
  @State page:string='load';
  @State music:boolean=true;
  @State efficient:boolean=false;
  @State level:number=1;
  @State status:string='';
  @State meter:number=-1;
  @State meterColor:string='#FFCF5D';
  @State ribbon:string='';
  @State note:string='';
  @State keys:string[]=[];
  @State pose:number=0;
  @State saving:boolean=false;
  @State failed:boolean=false;
  @State graphicsError:boolean=false;
  @State private previous:string='play';
  private keyShape:string='';
  private poses:string[]=['思考','挥杆','驾驶','平衡','走路','上菜','庆祝','掌勺'];

  aboutToAppear():void {
    this.game=makeStudio(this.gameId);
    this.game.newRound(1);
    this.context=this.getUIContext().getHostContext() as common.Context;
    if(!this.context){this.page='error';return;}
    this.observer.setDark(this.dark);
    this.monitor(this.context);
    this.audio.init(this.context,this.gameId);
    this.load();
  }
  private async monitor(ctx:common.Context):Promise<void> {
    await this.observer.attach(ctx,(px:number):number=>this.getUIContext().px2vp(px),
      (insets:YardInsets,bands:YardCrease[])=>{
        this.insets=insets;this.bands=bands;this.resize();
      },()=>this.suspend());
    if(this.disposed)return;
    try{
      const win=await window.getLastWindow(ctx);
      if(!this.disposed)this.fullScreen.enter(win,this.game.landscape);
    }catch(_){this.resize();}
  }
  aboutToDisappear():void {
    this.cancel();
    this.save();
    this.disposed=true;
    this.clock.stop();
    this.audio.release();
    this.fullScreen.release();
    this.observer.release();
    this.nativeStage=undefined;
  }

  private appearance():void {
    this.observer.setDark(this.dark);
    this.draw();
  }
  private mix():void {
    this.audio.configure(this.music&&this.page==='play'&&!this.layout.tiny,
      this.soundEnabled&&(this.page==='play'||this.page==='model'||this.page==='result'));
  }
  private resize(modeChange:boolean=false):void {
    const n=studioLayout(this.w,this.h,this.insets,this.bands,this.game.landscape&&this.page!=='model');
    if(JSON.stringify(n)===JSON.stringify(this.layout))return;
    this.cancel();
    if(!modeChange&&this.page==='play'&&this.game.active()&&
      (n.view.width!==this.layout.view.width||n.view.height!==this.layout.view.height||
        n.pane.x!==this.layout.pane.x||n.pane.y!==this.layout.pane.y||
        n.pane.width!==this.layout.pane.width||n.pane.height!==this.layout.pane.height))this.suspend();
    this.layout=n;
    this.refreshClock();
    this.draw();
  }
  private cancel():void {
    this.touchId=-1;
    this.game.cancel();
  }
  private async load():Promise<void> {
    if(!this.context)return;
    this.page='load';
    try{
      const raw=await PlayStore.read(this.context,this.gameId);
      const pref=await PlayStore.read(this.context,'studioMix');
      if(this.disposed)return;
      this.music=!pref.startsWith('0');
      this.efficient=pref.endsWith('1');
      if(raw && !this.game.restore(raw)){this.page='error';return;}
      this.ready=true;
      this.page=this.game.s.end?'result':this.game.active()?'pause':'play';
      this.update();
      this.draw();
      if(this.game.s.pending)this.publish();
      this.refreshClock();
    }catch(_){if(!this.disposed)this.page='error';}
  }
  private save():void {
    if(!this.context||!this.ready||this.disposed||this.guest)return;
    const serial=++this.request;
    this.sinceSave=0;
    PlayStore.put(this.context,this.gameId,this.game.save()).then((ok:boolean)=>{
      if(serial===this.request&&!this.disposed)this.failed=!ok;
    });
  }
  private preference():void {
    this.mix();
    if(this.context)PlayStore.put(this.context,'studioMix',(this.music?'1':'0')+(this.efficient?'1':'0'));
  }
  private async publish():Promise<void> {
    const ctx=this.context;
    if(!ctx||this.saving||!this.game.s.pending||this.guest)return;
    this.saving=true;
    this.failed=false;
    const state=this.game.s;
    const sid=this.gameId+'-'+state.pending+'-'+state.level;
    this.request++;
    try {
      if(!await PlayStore.put(ctx,this.gameId,this.game.save())){this.failed=true;return;}
      const ok=await this.report({sessionId:sid,eventId:sid+'-end',gameId:this.gameId,type:'sessionEnd',
        occurredAt:state.pending,isOfficial:true,facts:[{key:'won',value:state.end===1?1:0},
          {key:'score',value:state.points},{key:'mastered',value:state.master?1:0}]});
      if(!ok){this.failed=true;return;}
      state.pending=0;
      this.failed=!await PlayStore.put(ctx,this.gameId,this.game.save());
    }catch(_){this.failed=true;}
    finally{this.saving=false;}
  }
  private settle():void {
    if(this.page!=='play'||!this.game.s.end)return;
    this.draw();
    this.show('result');
    if(this.guest)return;
    this.game.s.pending=Date.now();
    this.recordScore(this.game.s.points);
    this.publish();
  }
  private start(level:number):void {
    if(this.saving||this.game.s.pending)return;
    this.game.newRound(level);
    this.show('play');
    this.save();
  }
  private update():void {
    if(!this.ready||this.disposed)return;
    const stat=this.game.status();
    const percent=Math.min(100,Math.round(100*this.game.meter()));
    if(this.meter!==percent)this.meter=percent;
    const color=this.game.meterColor(),ribbon=this.game.ribbon();
    if(this.meterColor!==color)this.meterColor=color;
    if(this.ribbon!==ribbon)this.ribbon=ribbon;
    const note=this.game.s.note||this.game.help.split('。')[0];
    const labels=this.game.labels();
    if(stat!==this.status)this.status=stat;
    if(note!==this.note){
      this.note=note;
      this.noteUntil=this.t+(this.game.active()?1.55:3.4);
      this.hintVisible=true;
    }
    if(this.moving!==this.game.active())this.moving=this.game.active();
    if(this.charged!==this.game.charged())this.charged=this.game.charged();
    if(this.game.s.level!==this.level)this.level=this.game.s.level;
    if(this.keyShape!==labels.join('|')){this.keyShape=labels.join('|');this.keys=labels;}
    this.settle();
    if(this.game.cue){this.audio.play(this.game.cue);this.game.cue='';}
  }

  private draw():void {
    const surface=this.nativeStage;
    if(!surface||!this.ready||this.disposed||this.layout.tiny||this.graphicsError)return;
    const v=this.layout.view;
    this.scene.begin(v.width/Math.max(1,v.height),this.t,this.dark,this.efficient||this.slow>20?930:this.page==='model'?1940:1440);
    const f=this.layout.frame;
    this.scene.frame(f.x,f.y,f.width,f.height,v.width,v.height);
    if(this.page==='model')this.scene.showcase(this.modelAngle,this.pose);
    else this.game.draw(this.scene);
    try{
      const ok=surface.present(this.scene.finish().buffer as ArrayBuffer);
      if(ok<0||(!ok&&++this.raf>100))this.failGraphics();
      if(ok>0)this.raf=0;
      if(ok===2)this.slow=Math.min(60,this.slow+6);
    }catch(_){this.failGraphics();}
  }
  private failGraphics():void {
    this.graphicsError=true;
    this.clock.stop();this.audio.configure(false,false);
  }
  private refreshClock():void {
    if(!this.ready||this.disposed||this.graphicsError)return;
    this.mix();
    if(this.layout.tiny || !this.nativeStage || (this.page!=='play'&&this.page!=='model')){
      this.clock.stop();
      return;
    }
    this.clock.start((dt:number)=>{
      if(this.disposed)return;
      this.t+=dt;this.sinceDraw+=dt;this.sinceSave+=dt;
      if(this.hintVisible && this.t>this.noteUntil && !this.isKitchen())this.hintVisible=false;
      const active=this.page==='play'&&this.game.active();
      const target=active?(this.efficient||this.slow>20?30:60):this.page==='model'?30:14;
      if(dt>.033)this.slow=Math.min(60,this.slow+2);
      else this.slow=Math.max(0,this.slow-1);
      if(active)this.game.advance(dt);
      else if(this.page==='play' && !this.game.s.end)this.game.idle(dt);
      if(this.sinceDraw<1/target-.002&&!this.game.s.end)return;
      this.sinceDraw=0;
      if(active)this.update();
      this.draw();
      if(active && this.sinceSave>=4)this.save();
    });
  }
  private show(mode:string):void {
    this.cancel();
    this.page=mode;
    this.resize(true);
    if(mode==='play'||mode==='model'){
      this.update();this.draw();
    }
    this.refreshClock();
  }
  private suspend():void {
    if(this.page==='play'||this.page==='model'){
      this.show('pause');this.save();
    }else this.audio.configure(false,false);
  }
  private leave():void {
    this.cancel();this.clock.stop();this.audio.configure(false,false);this.save();this.exitToHub();
  }
  private back():void {
    if(this.page==='play'||this.page==='result'||this.page==='error')this.leave();
    else if(this.page==='guide'||this.page==='awards'||this.page==='levels'||this.page==='options')this.show(this.previous);
    else if(this.page==='load')this.leave();
    else this.show('play');
  }
  private details(key:string):void {
    this.previous=this.page;
    this.show(key);
  }
  private handleSceneTouch(e:TouchEvent):void {
    if(this.graphicsError||this.layout.tiny||(this.page!=='play'&&this.page!=='model'))return;
    if(e.type===TouchType.Cancel||e.touches.length>1){this.cancel();return;}
    const done=e.type===TouchType.Up;
    const item=done?e.changedTouches[0]:e.touches[0];
    if(!item){this.cancel();return;}
    const x=item.x/this.layout.view.width,y=item.y/this.layout.view.height;
    const begin=e.type===TouchType.Down;
    if(begin){this.touchId=item.id;this.startX=x;this.startY=y;this.lastAngle=this.modelAngle;}
    if(item.id!==this.touchId)return;
    if(this.page==='model')this.modelAngle=this.lastAngle+(x-this.startX)*5;
    else{
      const size=this.layout.view;
      const sensitivity=this.game.landscape?Math.min(1.9,size.width/560):1;
      const f=this.layout.frame;
      this.game.touch((item.x-f.x)/f.width,(item.y-f.y)/f.height,
        (x-this.startX)*Math.max(1,sensitivity),y-this.startY,begin?0:done?2:1);
    }
    if(done)this.touchId=-1;
    this.update();
    if(!this.game.active()||done)this.draw();
    if(done)this.save();
  }
  private pressKey=(index:number,down:boolean):void=>{
    if(this.page!=='play'||this.disposed||this.graphicsError)return;
    this.game.press(index,down);
    if(!down)return;
    if(!this.game.cue)this.game.cue='tap';
    this.update();
    if(!this.game.active())this.draw();
  };
  private moveStick=(x:number,y:number):void=>{
    if(this.page==='play'&&!this.disposed&&!this.graphicsError)this.game.steer(x,y);
  };
  private handleAction(i:number):void {
    if(this.page==='model'){
      if(i===0)this.pose=(this.pose+this.poses.length-1)%this.poses.length;
      if(i===1)this.modelAngle+=Math.PI*.5;
      if(i===2)this.pose=(this.pose+1)%this.poses.length;
      this.draw();return;
    }
    if(this.page!=='play')return;
    this.game.action(i);
    if(!this.game.cue)this.game.cue='tap';
    this.update();this.draw();this.save();
  }
  private title():string {return moduleById(this.gameId).title;}
  private isKart():boolean {return this.gameId==='cushionKart';}
  private isKitchen():boolean {return this.gameId==='nightBistro'&&this.page!=='model';}
  private heading():string {
    if(this.page==='model')return '鸡仔造型室  ·  '+(this.pose+1)+' / '+this.poses.length;
    if(this.ribbon)return this.ribbon;
    const i=(this.level-1)%this.game.names.length;
    return (i+1)+' / '+this.game.names.length+'   '+this.game.names[i];
  }
  private surfaceColor():string {return this.dark?'#DC122529':'#CD1D3539';}
  private order():number[] {
    if(this.page==='model')return [0,1,2];
    return this.isKitchen()?[0,1,3,2,4]:[0,1,2,3,4];
  }
  private glyph(i:number):string {
    if(this.page==='model')return '';
    if(this.isKitchen())return ['egg','rice','','fish',''][i];
    if(this.gameId==='chickGolf')return ['ccw','minus','','plus','cw'][i];
    return ['ccw','','','hint','cw'][i];
  }
  private accent(i:number):boolean {
    if(!this.isKitchen())return i===(this.page==='model'?1:2);
    return (this.meterColor==='#51ED88'&&this.note.includes('上菜'))?i===4:i===2;
  }
  private showNote():string {
    if(this.failed)return '存档未完成，点此重试';
    if(this.page==='model')return '拖动旋转  ·  '+this.poses[this.pose];
    return this.note;
  }

  @Builder
  TopButton(icon:string, name:string, handler:()=>void){
    Button({type:ButtonType.Circle}){
      Image($rawfile(icon)).width(24).height(24).draggable(false)
    }.width(44).height(44).padding(0).backgroundColor(this.surfaceColor()).accessibilityText(name)
      .border({width:1,color:'#60FFFBED',radius:22}).onClick(handler)
  }

  @Builder
  HeadsUp(){
    Row({space:9}){
      this.TopButton(P.icon('back',true),this.page==='model'?'回到游戏':'返回大厅',()=>this.back())
      Column({space:2}){
        Text(this.heading()).fontWeight(FontWeight.Medium).fontColor('#FFE6AA')
          .width('100%').height(16).maxLines(1).minFontSize(10).maxFontSize(13)
        Text(this.page==='model'?this.poses[this.pose]:this.status).fontColor('#FFFEF1')
          .fontWeight(FontWeight.Bold).maxLines(1).minFontSize(10).maxFontSize(16).width('100%').height(19)
        if(this.meter>=0&&this.page!=='model'&&!this.isKitchen()){
          Progress({value:this.meter,total:100,type:ProgressType.Linear}).width('100%')
            .style({strokeWidth:4}).height(4).backgroundColor('#58677372').color('#FFCE5B')
        }
      }.padding({left:12,right:12}).backgroundColor(this.surfaceColor()).borderRadius(17)
        .height(50).layoutWeight(1).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Start)
    }.width(this.layout.title.width).height(50)
      .position({x:this.layout.title.x,y:this.layout.title.y})
    Row({space:8}){
      if(this.layout.tools.width>50){
        this.TopButton('gamesNext/yard3d/icons/'+(this.music?'music':'silent')+'_night.svg',
          this.music?'关闭音乐':'开启音乐',()=>{this.music=!this.music;this.preference();})
      }
      this.TopButton(P.icon('pause',true),'暂停和菜单',()=>this.suspend())
    }.width(this.layout.tools.width).height(44)
      .position({x:this.layout.tools.x,y:this.layout.tools.y})
    if(this.failed||this.page==='model'||this.hintVisible||this.isKitchen()){
      Row(){
        Text(this.showNote()).fontWeight(FontWeight.Medium).fontColor(this.failed?'#FFBB89':'#FFFAE8')
          .maxLines(2).minFontSize(11).maxFontSize(14).textAlign(TextAlign.Center)
          .constraintSize({maxWidth:this.layout.cue.width}).height(this.layout.cue.height)
          .padding({left:13,right:13,top:2,bottom:2})
          .borderRadius(17).backgroundColor(this.surfaceColor()).onClick(()=>{if(this.failed)this.save();})
      }.width(this.layout.cue.width).justifyContent(FlexAlign.Center)
        .position({x:this.layout.cue.x,y:this.layout.cue.y})
        .hitTestBehavior(this.failed?HitTestMode.Default:HitTestMode.None)
    }
  }

  @Builder
  Dock(){
    if(this.isKitchen()){
      Progress({value:this.meter,total:100,type:ProgressType.Linear}).style({strokeWidth:8})
        .color(this.meterColor).backgroundColor('#CE1E3434').width(this.layout.dock.width*.86).height(8)
        .position({x:this.layout.dock.x+this.layout.dock.width*.07,y:this.layout.dock.y-10})
    }
    Row({space:this.layout.dock.width<350?4:8}){
      ForEach(this.order(),(i:number)=>{
        Button({type:ButtonType.Normal}){
          Column({space:1}){
            if(this.glyph(i)){
              Image($rawfile('gamesNext/yard3d/hud/'+this.glyph(i)+'.svg')).width(23).height(23).draggable(false)
            }
            Text(this.page==='model'?['上一姿势','转身','下一姿势'][i]:this.keys[i])
              .width('97%').textAlign(TextAlign.Center).maxLines(1).minFontSize(10)
              .maxFontSize(this.glyph(i)?13:17).height(this.glyph(i)?17:24)
              .fontColor(this.accent(i)?'#402613':'#FFFDF3').fontWeight(FontWeight.Bold)
          }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        }.layoutWeight(this.accent(i)&&!this.isKitchen()?1.32:1).padding(0)
          .backgroundColor(this.accent(i)?'#FFD267':this.surfaceColor()).height('100%')
          .border({width:1.4,color:this.accent(i)?'#FFF4C3':'#93FFFEEC',radius:18})
          .shadow({color:'#33231A11',radius:7,offsetY:3}).onClick(()=>this.handleAction(i))
      },(i:number)=>this.page+'-'+i)
    }.width(this.layout.dock.width).height(this.layout.dock.height)
      .position({x:this.layout.dock.x,y:this.layout.dock.y})
  }

  @Builder
  Controls(){
    this.HeadsUp()
    if(this.game.landscape&&this.page!=='model'){
      Steering({area:this.layout.left,kart:this.isKart(),trigger:this.pressKey,steer:this.moveStick})
      Pedals({area:this.layout.right,kart:this.isKart(),moving:this.moving,charged:this.charged,trigger:this.pressKey})
    }else{
      this.Dock()
    }
  }

  @Builder
  Surface(){
    Stack({alignContent:Alignment.TopStart}){
      XComponent({id:'yard3d-'+this.gameId,type:XComponentType.SURFACE,libraryname:'yard3d'})
        .width('100%').height('100%').hitTestBehavior(HitTestMode.None)
        .onLoad((event?:object)=>{
          this.nativeStage=event as NativeStage;
          this.raf=0;this.draw();this.refreshClock();
        })
        .onDestroy(()=>{this.nativeStage=undefined;this.clock.stop();})
      Row().width('100%').height('100%').backgroundColor(Color.Transparent)
        .onTouch((e:TouchEvent)=>this.handleSceneTouch(e))
      if(this.graphicsError){
        Column({space:8}){
          Text('当前三维画面没有启动').fontColor(P.ink(this.dark)).fontSize(18)
          Button('返回大厅').onClick(()=>this.leave())
        }.width('100%').height('100%').justifyContent(FlexAlign.Center).backgroundColor(P.fern(this.dark))
      }
    }.width(this.layout.view.width).height(this.layout.view.height)
      .position({x:this.layout.view.x,y:this.layout.view.y})
  }

  @Builder
  Panel(){
    Scroll(){
      Column({space:this.layout.pane.height<380?8:12}){
        Row({space:10}){
          Image($rawfile(gameLogoPath(this.gameId))).width(46).height(46)
          Text(this.page==='result'?(this.game.s.end===1?'挑战成功':'本局结束'):this.page==='pause'?'歇一会儿':
            this.page==='awards'?'本游戏成就':this.page==='levels'?'选择关卡':this.page==='options'?'音画设置':this.page==='error'?'存档未能读取':this.title())
            .fontSize(21).fontWeight(FontWeight.Bold).fontColor(P.ink(this.dark)).layoutWeight(1)
        }.width('100%')
        if(this.page==='error'){
          YardButton({label:'重试读取',dark:this.dark,press:()=>this.load()})
          YardButton({label:'临时游玩，保留原存档',dark:this.dark,press:()=>{
            this.guest=true;this.ready=true;this.start(1);
          }})
        }else if(this.page==='options'){
          YardButton({label:'返回',dark:this.dark,icon:'back',press:()=>this.back()})
          Row({space:8}){
            YardButton({label:this.music?'音乐开':'音乐关',dark:this.dark,compact:true,
              press:()=>{this.music=!this.music;this.preference();}}).layoutWeight(1)
            YardButton({label:this.soundEnabled?'音效开':'音效关',dark:this.dark,compact:true,
              press:()=>this.updateSound(!this.soundEnabled)}).layoutWeight(1)
          }.width('100%')
          YardButton({label:this.efficient?'画质 · 省电':'画质 · 自适应',dark:this.dark,
            press:()=>{this.efficient=!this.efficient;this.preference();}})
        }else if(this.page==='levels'){
          YardButton({label:'返回',dark:this.dark,icon:'back',press:()=>this.back()})
          Text('选择后从该关重新开始。').fontSize(14).fontColor(P.soft(this.dark)).width('100%')
          ForEach(this.game.names,(name:string,i:number)=>{
            YardButton({label:(i+1)+'  ·  '+name,dark:this.dark,
              color:(this.level-1)%this.game.names.length===i?'pine':'paper',press:()=>this.start(i+1)})
          },(name:string)=>name)
        }else if(this.page==='awards'){
          YardButton({label:'返回',dark:this.dark,color:'pine',press:()=>this.back()})
          PocketMedals({gameId:this.gameId,collection:this.collection,dark:this.dark})
        }else if(this.page==='guide'){
          YardButton({label:'继续游戏',dark:this.dark,color:'pine',press:()=>this.show('play')})
          Text(this.game.help).fontSize(15).lineHeight(24).fontColor(P.ink(this.dark)).width('100%')
        }else{
          if(this.page==='result'){
            Text(this.note+'    '+this.game.s.points+' 分 · 最佳 '+this.best).fontSize(15).fontColor(P.pine(this.dark))
          }
          YardButton({label:this.failed?'保存失败，重试':this.saving?'正在保存…':this.page!=='result'?'继续游戏':
            this.game.s.end===1?'下一关':'再试一次',dark:this.dark,color:'pine',press:()=>{
              if(this.failed){if(this.game.s.pending)this.publish();else this.save();}
              else if(this.page==='result')this.start((this.level-(this.game.s.end===1?0:1))%this.game.names.length+1);
              else this.show('play');
            }}).enabled(!this.saving)
          if(this.page==='pause'){
            Row({space:7}){
              YardButton({label:'重来',icon:'retry',dark:this.dark,compact:true,
                press:()=>this.start(this.level)}).layoutWeight(1)
              YardButton({label:'玩法',dark:this.dark,compact:true,
                press:()=>this.details('guide')}).layoutWeight(1)
              YardButton({label:'造型室',dark:this.dark,compact:true,
                press:()=>this.show('model')}).layoutWeight(1)
            }.width('100%')
          }
          Row({space:8}){
            YardButton({label:'成就',dark:this.dark,icon:'check',press:()=>this.details('awards')}).layoutWeight(1)
            YardButton({label:'返回大厅',dark:this.dark,icon:'back',compact:true,press:()=>this.leave()}).layoutWeight(1)
          }.width('100%')
          Row({space:8}){
            YardButton({label:'选择关卡',dark:this.dark,icon:'book',compact:true,
              press:()=>this.details('levels')}).layoutWeight(1).enabled(!this.saving && !this.game.s.pending)
            YardButton({label:'音画设置',dark:this.dark,compact:true,press:()=>this.details('options')}).layoutWeight(1)
          }.width('100%')
        }
        if(this.page==='guide'||this.page==='error'){
          YardButton({label:'返回大厅',icon:'back',dark:this.dark,press:()=>this.leave()})
        }
      }.width('100%').padding(this.layout.pane.height<380?14:18)
    }.width(Math.min(this.layout.pane.width-28,385)).constraintSize({maxHeight:this.layout.pane.height-30})
      .backgroundColor(P.paper(this.dark)).borderRadius(24).clip(true)
  }

  build(){
    Stack({alignContent:Alignment.TopStart}){
      if(this.layout.tiny){
        Column({space:10}){
          Text('请旋转或展开屏幕，进度会保留。').fontSize(15).fontColor(P.ink(this.dark))
          Button('返回大厅').onClick(()=>this.leave())
        }.width(this.layout.pane.width).height(this.layout.pane.height).justifyContent(FlexAlign.Center)
          .position({x:this.layout.pane.x,y:this.layout.pane.y})
      }else{
        Stack({alignContent:Alignment.TopStart}){
          this.Surface()
          if((this.page==='play'||this.page==='model')&&!this.graphicsError){this.Controls()}
        }.width('100%').height('100%').enabled(this.page==='play'||this.page==='model')
          .accessibilityLevel(this.page==='play'||this.page==='model'?'auto':'no-hide-descendants')
        if(this.page!=='play'&&this.page!=='model'){
          Stack({alignContent:Alignment.TopStart}){
            Stack(){
              if(this.page==='load'){LoadingProgress().width(42).height(42)}
              else {this.Panel()}
            }.width(this.layout.pane.width).height(this.layout.pane.height)
              .position({x:this.layout.pane.x,y:this.layout.pane.y})
          }.width('100%').height('100%').backgroundColor('#8030433A')
        }
      }
    }.width('100%').height('100%').backgroundColor(P.paper(this.dark))
      .expandSafeArea([SafeAreaType.SYSTEM,SafeAreaType.CUTOUT],
        [SafeAreaEdge.TOP,SafeAreaEdge.BOTTOM,SafeAreaEdge.START,SafeAreaEdge.END])
      .onAreaChange((_old:Area,area:Area)=>{
        this.w=Number(area.width);this.h=Number(area.height);
        this.observer.measure();this.resize();
      })
  }
}
