import { AchievementEvent } from '../../shell/AchievementModule';
import { common } from '@kit.AbilityKit';
import { CASES, PLACES } from './game/Cases';
import { YardGame, YardView } from './game/YardGame';
import { YardStorage } from './platform/YardStorage';
import { YardAudio } from './platform/YardAudio';
import { YardWindow } from './platform/YardWindow';
import { YardBoard } from './ui/YardBoard';
import { YardButton, RoundButton } from './ui/Buttons';
import { YardToolbar } from './ui/YardToolbar';
import { YardSheet } from './ui/YardSheet';
import { P } from './ui/Palette';
import { arrange, YardLayout, YardInsets, YardCrease } from './ui/YardLayout';

@Component
export struct OddYardPage {
  @Prop @Watch('themeChanged') dark: boolean = false;
  @Prop @Watch('soundChanged') soundEnabled: boolean = true;
  @Prop @Watch('exitRequested') exitRequest: number = 0;
  exitToHub: () => void = () => {};
  updateSound: (enabled: boolean) => void = () => {};
  recordScore: (solved: number) => void = () => {};
  reportAchievementEvent: (event: AchievementEvent) => Promise<boolean> = async () => false;
  private game: YardGame = new YardGame();
  private store: YardStorage = new YardStorage();
  private audio: YardAudio = new YardAudio();
  private observer: YardWindow = new YardWindow();
  private context: common.Context | undefined = undefined;
  private scroll: Scroller = new Scroller();
  private insets: YardInsets = { top: 26, bottom: 18, left: 0, right: 0 };
  private hinges: YardCrease[] = [];
  @State widthVp: number = 390;
  @State heightVp: number = 844;
  private timer: number = -1;
  private epoch: number = 0;
  private writeVersion: number = 0;
  private alive: boolean = true;
  private loaded: boolean = false;
  @State frame: YardView = this.game.view();
  @State layout: YardLayout = arrange(390, 844, this.insets);
  @State mode: string = 'loading';
  @State failed: boolean = false;
  @State temporary: boolean = false;

  aboutToAppear(): void {
    const context = this.getUIContext().getHostContext() as common.Context;
    if (context === undefined) {
      this.mode = 'error';
      return;
    }
    this.context = context;
    this.soundChanged();
    this.audio.init(context);
    this.observer.setDark(this.dark);
    this.observer.attach(context, (px: number): number => this.getUIContext().px2vp(px),
      (safe: YardInsets, folds: YardCrease[]) => {
        this.insets = safe;
        this.hinges = folds;
        this.reflow();
      }, () => this.suspend());
    this.load();
  }

  aboutToDisappear(): void {
    this.stop();
    this.save();
    this.alive = false;
    this.observer.release();
    this.audio.release();
  }

  private exitRequested(): void {
    if (this.mode === 'book' || this.mode === 'help') {
      this.command('close');
      return;
    }
    this.stop();
    this.save();
    this.exitToHub();
  }

  private soundChanged(): void {
    this.audio.setEnabled(this.soundEnabled);
  }

  private themeChanged(): void {
    this.observer.setDark(this.dark);
  }

  private reflow(): void {
    const next = arrange(this.widthVp, this.heightVp, this.insets, this.hinges);
    if (JSON.stringify(this.layout) === JSON.stringify(next)) {
      return;
    }
    if (this.frame.preview) {
      this.stop();
      this.frame = this.game.view();
    }
    this.layout = next;
    if (next.content <= next.rail.height && this.loaded) {
      this.scroll.scrollTo({ xOffset: 0, yOffset: 0 });
    }
  }

  private async load(): Promise<void> {
    if (this.context === undefined) {
      this.mode = 'error';
      return;
    }
    this.mode = 'loading';
    try {
      const raw = await this.store.load(this.context);
      if (!this.alive) {
        return;
      }
      if (raw.length > 0 && !this.game.restore(raw)) {
        this.mode = 'error';
        return;
      }
      this.loaded = true;
      this.frame = this.game.view();
      this.audio.setEnabled(this.soundEnabled);
      this.themeChanged();
      this.mode = this.frame.won ? 'win' : '';
      if (!raw) {
        this.save();
      }
    } catch (_) {
      if (this.alive) {
        this.mode = 'error';
      }
    }
  }

  private save(): void {
    if (!this.loaded || this.temporary || !this.alive || this.context === undefined) {
      return;
    }
    const revision = ++this.writeVersion;
    this.store.save(this.context, this.game.serialize()).then((ok: boolean) => {
      if (this.alive && revision === this.writeVersion) {
        this.failed = !ok;
      }
    });
  }

  private suspend(): void {
    this.stop();
    this.audio.silence();
    if (this.loaded) {
      this.frame = this.game.view();
      if (!this.mode) {
        this.mode = 'pause';
      }
      this.save();
    }
  }

  private stop(): void {
    this.epoch++;
    clearTimeout(this.timer);
    this.timer = -1;
    this.game.cancelPreview();
    this.game.clearError();
  }

  private schedule(): void {
    if (!this.frame.preview && this.frame.mistake < 0) {
      return;
    }
    const generation = this.epoch;
    const wait = this.frame.preview ? (CASES[this.frame.stage].id === 'bush' ? 1900 : 900) : 480;
    this.timer = setTimeout(() => {
      if (!this.alive || generation !== this.epoch || this.mode) {
        return;
      }
      this.game.clearError();
      this.game.tick();
      this.frame = this.game.view();
      if (this.frame.preview) {
        this.audio.play('tap');
        this.schedule();
      }
    }, wait);
  }

  private update(effect: string): void {
    this.frame = this.game.view();
    this.audio.setEnabled(this.soundEnabled);
    if (effect) {
      this.audio.play(effect);
    }
    if (this.frame.won) {
      this.mode = 'win';
    }
    this.schedule();
    this.save();
  }

  private choose(i: number): void {
    if (this.mode || !this.loaded || this.frame.preview || this.frame.won) {
      return;
    }
    this.stop();
    const effect = this.game.tap(i);
    this.update(effect);
    if (effect === 'stamp' && !this.temporary) {
      const at = Date.now();
      const sid = 'yard-' + at + '-' + this.frame.stage;
      this.recordScore(this.frame.progress);
      this.reportAchievementEvent({ gameId: 'oddYard', sessionId: sid, eventId: sid + ':win', type: 'sessionEnd',
        occurredAt: at, isOfficial: true, facts: [{ key: 'solved', value: this.frame.progress },
          { key: 'gold', value: this.frame.hints === 0 ? 1 : 0 }] });
    }
  }

  private go(stage: number): void {
    if (!this.loaded || !this.game.open(stage)) {
      return;
    }
    this.stop();
    this.mode = '';
    this.scroll.scrollTo({ xOffset: 0, yOffset: 0 });
    this.update('tap');
  }

  private command(action: string): void {
    if (action === 'home') {
      this.exitRequested();
      return;
    }
    if (action === 'load') {
      this.load();
      return;
    }
    if (action === 'guest') {
      this.temporary = true;
      this.loaded = true;
      this.mode = '';
      return;
    }
    if (!this.loaded) {
      return;
    }
    if (action === 'sound') {
      this.updateSound(!this.soundEnabled);
      return;
    }
    if (action === 'save') {
      this.save();
      return;
    }
    if (this.frame.preview && (action === 'tool' || action === 'hint')) {
      return;
    }
    this.stop();
    if (action === 'pause' || action === 'book' || action === 'help') {
      this.audio.silence();
      this.mode = action;
      this.frame = this.game.view();
      return;
    }
    if (action === 'close') {
      this.mode = this.frame.won ? 'win' : '';
      return;
    }
    if (action === 'next') {
      this.go(this.frame.stage + 1);
      return;
    }
    if (action === 'replay' || action === 'retry') {
      this.game.retry();
      this.mode = '';
    } else if (action === 'hint') {
      this.game.hint();
    } else if (action === 'tool') {
      this.game.tool();
    }
    this.update(action === 'tool' ? 'tool' : 'tap');
  }

  private railWidth(): number {
    return Math.min(this.layout.rail.width - 28, 560);
  }

  @Builder
  Header() {
    Row({ space: 8 }) {
      RoundButton({ dark: this.dark, icon: 'back', name: '返回大厅', press: () => this.exitRequested() })
      Text('小院不对劲').fontWeight(FontWeight.Bold).fontColor(P.pine(this.dark))
        .maxLines(1).minFontSize(16).maxFontSize(22).layoutWeight(1)
      RoundButton({ dark: this.dark, icon: this.soundEnabled ? 'sound' : 'mute',
        name: this.soundEnabled ? '关闭音效' : '开启音效', press: () => this.command('sound') })
      RoundButton({ dark: this.dark, icon: 'pause', name: '暂停', press: () => this.command('pause') })
    }.width('100%').height(54)
  }

  @Builder
  Goal() {
    Column({ space: this.layout.goal < 108 ? 3 : 7 }) {
      Row({ space: 8 }) {
        Text(PLACES[Math.floor(this.frame.stage/6)] + '   ·   第 ' + (this.frame.stage + 1) + ' 关')
          .fontColor(P.pine(this.dark)).fontWeight(FontWeight.Medium).fontSize(13)
          .padding({ left: 12, right: 12, top: 4, bottom: 4 }).backgroundColor(P.fern(this.dark)).borderRadius(20)
        Blank()
        Image($rawfile(P.art('seal'))).width(22).height(22).accessibilityLevel('no')
        Text(this.frame.progress + ' / ' + CASES.length).fontColor(P.soft(this.dark)).fontSize(14)
      }.width('100%')
      Text(CASES[this.frame.stage].title).fontSize(25).fontWeight(FontWeight.Bold).fontColor(P.ink(this.dark))
        .maxLines(1).minFontSize(18).maxFontSize(25).width('100%')
      Text(CASES[this.frame.stage].goal).fontSize(16).fontColor(P.soft(this.dark))
        .maxLines(3).minFontSize(13).maxFontSize(16).width('100%').layoutWeight(1)
        .align(Alignment.TopStart)
    }.height(this.layout.goal).width('100%')
  }

  @Builder
  Actions() {
    Column() {
      if (this.frame.tool !== '') {
        Row({ space: 10 }) {
          if (this.frame.status) {
            Text(this.frame.status).fontColor(P.pine(this.dark)).fontSize(15).fontWeight(FontWeight.Medium)
              .maxLines(1).minFontSize(12).maxFontSize(15)
          }
          YardButton({ label: this.frame.tool, color: 'pine', icon: 'action', dark: this.dark,
            press: () => this.command('tool') }).layoutWeight(1).enabled(!this.frame.preview)
        }.width('100%').height(48)
      }
      Row({ space: 8 }) {
        if (!this.frame.tool && this.railWidth() > 274) {
          Image($rawfile(P.art('detective'))).width(44).height(44).accessibilityLevel('no')
        }
        Text(this.failed ? '保存失败，点此重试' : this.temporary && !this.frame.note ? '临时游玩中，进度不会写入' :
          this.frame.note || (this.frame.tool ? '可以反复操作，慢慢观察。' :
          this.frame.status ? '当前进度   ' + this.frame.status : '找不到时，可以点提示。'))
          .layoutWeight(1).fontSize(14).minFontSize(11).maxFontSize(14).maxLines(this.frame.tool ? 2 : 3)
          .textAlign(this.frame.tool ? TextAlign.Center : TextAlign.Start)
          .fontColor(this.frame.mistake >= 0 || this.failed ? P.amber(this.dark) : P.soft(this.dark))
      }.width('100%').height(this.frame.tool ? (this.layout.controls < 148 ? 28 : 36) : (this.layout.controls < 148 ? 60 : 74))
        .padding({ left: this.frame.tool ? 0 : 10, right: this.frame.tool ? 0 : 10 })
        .backgroundColor(this.frame.tool ? Color.Transparent : P.fern(this.dark)).borderRadius(20)
        .onClick(() => { if (this.failed) { this.command('save'); } })
      YardToolbar({ dark: this.dark, widthVp: this.railWidth(), heightVp: this.layout.controls < 148 ? 48 : 52,
        previewing: this.frame.preview, invoke: (name: string) => this.command(name) })
        .margin({ top: this.frame.tool ? (this.layout.controls < 148 ? 8 : 12) : 14 })
    }.height(this.layout.controls).width('100%').justifyContent(FlexAlign.End)
  }

  @Builder
  Board() {
    YardBoard({ frame: this.frame, dark: this.dark, edge: this.layout.puzzle.width,
      choose: (i: number) => this.choose(i) })
  }

  @Builder
  Album() {
    Column() {
      Column({ space: 12 }) {
        Row({ space: 10 }) {
          Image($rawfile(P.icon('book', this.dark))).width(25).height(25)
          Text('侦探手账').fontSize(20).fontWeight(FontWeight.Bold).fontColor(P.pine(this.dark))
        }
        ForEach([0, 1, 2], (part: number) => {
          Column({ space: 6 }) {
            Row({ space: 8 }) {
              Image($rawfile(P.art(['chick','frog','on'][part]))).width(31).height(31)
              Text(PLACES[part]).fontColor(P.ink(this.dark)).fontSize(16).fontWeight(FontWeight.Medium)
              Blank()
              Text(this.frame.stamps.slice(part*6, part*6 + 6).filter((v: number) => v > 0).length + ' / 6')
                .fontColor(P.soft(this.dark)).fontSize(14)
            }.width('100%')
            Row() {
              ForEach([0,1,2,3,4,5], (k: number) => {
                Image($rawfile(P.art(this.frame.stamps[part*6+k] === 1 ? 'tick' : 'seal')))
                  .opacity(this.frame.stamps[part*6+k] === 0 ? .18 : 1)
                  .width(25).height(25)
              })
            }.width('100%').justifyContent(FlexAlign.SpaceBetween)
          }.padding(10).width('100%').backgroundColor(Math.floor(this.frame.stage/6) === part ?
            P.fern(this.dark) : P.tile(this.dark)).borderRadius(18)
        })
      }.width(Math.min(334, this.layout.album.width - 26))
        .onClick(() => this.command('book')).accessibilityText('打开侦探手账')
    }.justifyContent(FlexAlign.Center).width(this.layout.album.width).height(this.layout.album.height)
      .position({ x: this.layout.album.x, y: this.layout.album.y })
  }

  @Builder
  Play() {
    if (this.layout.album.width > 0) {
      this.Album()
    }
    if (this.layout.wide) {
      Stack() { this.Board() }
        .width(this.layout.puzzle.width).height(this.layout.puzzle.height)
        .position({ x: this.layout.puzzle.x, y: this.layout.puzzle.y })
    }
    Scroll(this.scroll) {
      Column({ space: this.layout.gap }) {
        this.Header()
        this.Goal()
        if (!this.layout.wide) {
          this.Board()
        }
        this.Actions()
      }.width(this.railWidth()).height(Math.max(this.layout.content, this.layout.rail.height))
        .justifyContent(FlexAlign.Center)
    }.width(this.layout.rail.width).height(this.layout.rail.height)
      .position({ x: this.layout.rail.x, y: this.layout.rail.y })
      .scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
      .enableScrollInteraction(this.layout.content > this.layout.rail.height)
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($rawfile(P.art('sprig'))).width(130).height(154).opacity(.19)
        .position({ x: -20, y: -26 }).accessibilityLevel('no')
      if (this.layout.rail.height - this.layout.content > 228) {
        Image($rawfile(P.art('sprig'))).width(104).height(114).rotate({ angle: 180 }).opacity(.20)
          .position({ x: this.widthVp-90, y: this.heightVp-102 }).accessibilityLevel('no')
      }
      if (this.layout.small) {
        Column({ space: 8 }) {
          Text('展开屏幕或放大窗口后继续').fontSize(14).fontColor(P.ink(this.dark)).textAlign(TextAlign.Center)
          RoundButton({ dark: this.dark, icon: 'back', name: '返回大厅', press: () => this.exitToHub() })
        }.justifyContent(FlexAlign.Center)
          .width(this.layout.pane.width).height(this.layout.pane.height)
          .position({ x: this.layout.pane.x, y: this.layout.pane.y })
      } else {
        Stack({ alignContent: Alignment.TopStart }) {
          this.Play()
        }.width('100%').height('100%').enabled(!this.mode)
          .accessibilityLevel(this.mode ? 'no-hide-descendants' : 'auto')
        if (this.mode) {
          Stack({ alignContent: Alignment.TopStart }) {
            YardSheet({ mode: this.mode, frame: this.frame, dark: this.dark,
              boxWidth: this.layout.pane.width, boxHeight: this.layout.pane.height, failed: this.failed,
              command: (action: string) => this.command(action), go: (stage: number) => this.go(stage)
            }).position({ x: this.layout.pane.x, y: this.layout.pane.y })
          }.width('100%').height('100%').backgroundColor('#88303A31')
        }
      }
    }.width('100%').height('100%').backgroundColor(P.paper(this.dark))
      .onAreaChange((_old: Area, area: Area) => {
        this.widthVp = Number(area.width);
        this.heightVp = Number(area.height);
        this.observer.measure();
        this.reflow();
      })
  }
}
