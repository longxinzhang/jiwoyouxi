import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { AchievementEvent, AchievementState } from '../../shell/AchievementModule';
import { moduleById, gameLogoPath } from '../../shell/GameRegistry';
import { P } from '../oddYard/ui/Palette';
import { YardButton, RoundButton } from '../oddYard/ui/Buttons';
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
    if(this.disposed||!this.game.landscape)return;
    try{
      const win=await window.getLastWindow(ctx);
      if(!this.disposed)await win.setPreferredOrientation(window.Orientation.AUTO_ROTATION_LANDSCAPE);
    }catch(_){this.resize();}
  }
  aboutToDisappear():void {
    this.cancel();
    this.save();
    this.disposed=true;
    this.clock.stop();
    this.audio.release();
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
  private resize():void {
    const n=studioLayout(this.w,this.h,this.insets,this.bands,this.game.landscape);
    if(JSON.stringify(n)===JSON.stringify(this.layout))return;
    this.cancel();
    if(this.page==='play' && this.game.active())this.suspend();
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
    if(note!==this.note)this.note=note;
    if(this.game.s.level!==this.level)this.level=this.game.s.level;
    if(this.keyShape!==labels.join('|')){this.keyShape=labels.join('|');this.keys=labels;}
    this.settle();
    if(this.game.cue){this.audio.play(this.game.cue);this.game.cue='';}
  }

  private draw():void {
    const surface=this.nativeStage;
    if(!surface||!this.ready||this.disposed||this.layout.tiny||this.graphicsError)return;
    const v=this.layout.view;
    this.scene.begin(v.width/Math.max(1,v.height),this.t,this.dark,this.efficient||this.slow>20?930:1440);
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
    else this.game.touch(x,y,x-this.startX,y-this.startY,begin?0:done?2:1);
    if(done)this.touchId=-1;
    this.update();
    if(!this.game.active()||done)this.draw();
    if(done)this.save();
  }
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
  private chosenKeys():string[] {return this.page==='model'?['上一姿势','转身','下一姿势']:this.keys;}
  private title():string {return moduleById(this.gameId).title;}
  private railWidth():number {return Math.min(520,this.layout.hud.width);}
  private small():boolean {return this.railWidth()<312;}
  private summary():string {
    return this.page==='model'?'造型室  ·  '+this.poses[this.pose]:this.status;
  }
  private headerLabel():string {
    return this.page==='model'?'鸡仔造型室':this.title();
  }

  @Builder
  Header(){
    Row({space:7}){
      RoundButton({icon:'back',name:this.page==='model'?'回到游戏':'返回大厅',dark:this.dark,press:()=>this.back()})
      Text(this.headerLabel()).layoutWeight(1).fontColor(P.pine(this.dark)).fontWeight(FontWeight.Bold)
        .maxLines(1).minFontSize(13).maxFontSize(21)
      Button({type:ButtonType.Circle}){
        Image($rawfile('gamesNext/yard3d/icons/'+(this.music?'music':'silent')+(this.dark?'_night':'')+'.svg'))
          .width(24).height(24)
      }.width(44).height(44).backgroundColor(P.tile(this.dark)).border({width:1,color:P.line(this.dark),radius:22})
        .accessibilityText(this.music?'关闭音乐':'开启音乐')
        .onClick(()=>{this.music=!this.music;this.preference();})
      RoundButton({icon:'pause',name:'暂停',dark:this.dark,press:()=>this.suspend()})
    }.width('100%').height(48)
  }

  @Builder
  Info(){
    Column({space:2}){
      Row({space:10}){
        Text(this.summary()).fontColor(P.ink(this.dark)).fontWeight(FontWeight.Bold)
          .maxLines(1).minFontSize(11).maxFontSize(16).layoutWeight(1)
        if(this.page!=='model'){
          Text('最佳 '+this.best).fontSize(12).fontColor(P.amber(this.dark))
        }
      }.width('100%')
      Text(this.failed?'存档未完成，点此重试':this.page==='model'?'拖动旋转，查看鸡仔的不同姿势':this.note)
        .fontColor(this.failed?P.amber(this.dark):P.soft(this.dark)).maxLines(2).width('100%')
        .minFontSize(11).maxFontSize(14).layoutWeight(1)
        .onClick(()=>{if(this.failed)this.save();})
    }.height(60).width('100%').padding({top:6,bottom:5,left:11,right:11})
      .backgroundColor(P.fern(this.dark)).borderRadius(17)
  }

  @Builder
  ActionRow(){
    Row({space:5}){
      ForEach(this.chosenKeys(),(label:string,i:number)=>{
        Button(label,{type:ButtonType.Normal}).height(47).layoutWeight(1).padding(0)
          .fontWeight(FontWeight.Medium).fontSize(this.small()?13:15).borderRadius(14)
          .backgroundColor(i===Math.floor(this.chosenKeys().length/2)?'#F8C35C':'#32705C')
          .fontColor(i===Math.floor(this.chosenKeys().length/2)?'#462E1A':'#FFF9E2')
          .onClick(()=>this.handleAction(i))
      },(label:string,i:number)=>this.page+'-'+i+'-'+label)
    }.width('100%').height(47)
  }

  @Builder
  Extras(){
    Row({space:8}){
      YardButton({label:'玩法',icon:'book',dark:this.dark,compact:this.small(),
        press:()=>this.details('guide')}).layoutWeight(1)
      YardButton({label:'重来',icon:'retry',dark:this.dark,compact:this.small(),
        press:()=>this.start(this.level)}).layoutWeight(1)
      YardButton({label:this.page==='model'?'返回':'鸡仔',icon:'check',dark:this.dark,compact:this.small(),
        press:()=>this.show(this.page==='model'?'play':'model')}).layoutWeight(1)
    }.width('100%').height(48)
  }

  @Builder
  FoldBook(){
    Stack(){
      Scroll(){
        Column({space:12}){
          Row({space:8}){
            Image($rawfile(P.icon('book',this.dark))).width(23).height(23)
            Text('玩法手册').fontSize(19).fontWeight(FontWeight.Bold).fontColor(P.pine(this.dark))
          }.width('100%')
          Text(this.game.help).fontSize(15).lineHeight(24).fontColor(P.ink(this.dark)).width('100%')
          Text('本游戏成就').fontSize(17).fontWeight(FontWeight.Bold).fontColor(P.pine(this.dark)).width('100%')
          PocketMedals({gameId:this.gameId,collection:this.collection,dark:this.dark})
        }.padding(14).width('100%')
      }.width(Math.min(410,this.layout.book.width-20))
        .constraintSize({maxHeight:this.layout.book.height-22}).backgroundColor(P.fern(this.dark))
        .clip(true).borderRadius(20)
    }.width(this.layout.book.width).height(this.layout.book.height)
      .position({x:this.layout.book.x,y:this.layout.book.y})
  }

  @Builder
  Controls(){
    Column({space:this.layout.high?16:5}){
      this.Header()
      if(this.layout.high){
        Image($rawfile(gameLogoPath(this.gameId))).width(78).height(78).draggable(false)
        Text(this.page==='model'?('姿势 '+(this.pose+1)+' / '+this.poses.length):this.game.names[(this.level-1)%this.game.names.length]).fontSize(23).fontColor(P.ink(this.dark)).fontWeight(FontWeight.Bold)
      }
      if(!this.layout.dual){
        Row().height(this.layout.view.height).width('100%').hitTestBehavior(HitTestMode.None)
      }
      this.Info()
      this.ActionRow()
      this.Extras()
    }.width(this.railWidth()).height(this.layout.hud.height).justifyContent(FlexAlign.Center)
      .position({x:this.layout.hud.x+(this.layout.hud.width-this.railWidth())/2,y:this.layout.hud.y})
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
      Row(){
        Text(((this.level-1)%this.game.names.length+1)+' / '+this.game.names.length+'   '+this.game.names[(this.level-1)%this.game.names.length])
          .fontSize(12).fontWeight(FontWeight.Medium).fontColor('#FFF5D4')
          .padding({left:11,right:11,top:6,bottom:6}).borderRadius(15).backgroundColor('#B128403A')
      }.position({x:11,y:11}).visibility(this.page==='model'?Visibility.Hidden:Visibility.Visible)
      if(this.page!=='model' && this.ribbon){
        Text(this.ribbon).fontWeight(FontWeight.Medium).maxLines(1).minFontSize(11).maxFontSize(16)
          .padding({left:12,right:12,top:7,bottom:7}).borderRadius(14).fontColor('#FFF8E0')
          .backgroundColor('#DF263D39').position({x:'7%',y:this.layout.view.height-63})
          .width('86%').textAlign(TextAlign.Center)
      }
      if(this.page!=='model' && this.meter>=0){
        Progress({value:this.meter,total:100,type:ProgressType.Linear})
          .style({strokeWidth:6}).width('78%').color(this.meterColor).backgroundColor('#82304038')
          .position({x:'11%',y:this.layout.view.height-15})
      }
      Row().width('100%').height('100%').backgroundColor(Color.Transparent)
        .onTouch((e:TouchEvent)=>this.handleSceneTouch(e))
      if(this.graphicsError){
        Column({space:8}){
          Text('当前三维画面没有启动').fontColor(P.ink(this.dark)).fontSize(18)
          Button('返回大厅').onClick(()=>this.leave())
        }.width('100%').height('100%').justifyContent(FlexAlign.Center).backgroundColor(P.fern(this.dark))
      }
    }.width(this.layout.view.width).height(this.layout.view.height).clip(true).borderRadius(23)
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
            Text(this.note+'    '+this.game.s.points+' 分').fontSize(15).fontColor(P.pine(this.dark))
          }
          YardButton({label:this.failed?'保存失败，重试':this.saving?'正在保存…':this.page!=='result'?'继续游戏':
            this.game.s.end===1?'下一关':'再试一次',dark:this.dark,color:'pine',press:()=>{
              if(this.failed){if(this.game.s.pending)this.publish();else this.save();}
              else if(this.page==='result')this.start((this.level-(this.game.s.end===1?0:1))%this.game.names.length+1);
              else this.show('play');
            }}).enabled(!this.saving)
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
          if(this.layout.book.width>0){this.FoldBook()}
          this.Controls()
          this.Surface()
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
      .onAreaChange((_old:Area,area:Area)=>{
        this.w=Number(area.width);this.h=Number(area.height);
        this.observer.measure();this.resize();
      })
  }
}
