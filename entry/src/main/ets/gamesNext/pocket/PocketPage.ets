import { common } from '@kit.AbilityKit';
import { PocketMedals } from './ui/PocketMedals';
import { resultEvent } from './Goals';
import { AchievementEvent, AchievementState } from '../../shell/AchievementModule';
import { gameLogoPath, moduleById } from '../../shell/GameRegistry';
import { YardWindow } from '../oddYard/platform/YardWindow';
import { YardAudio } from '../oddYard/platform/YardAudio';
import { P } from '../oddYard/ui/Palette';
import { RoundButton, YardButton } from '../oddYard/ui/Buttons';
import { arrange, YardLayout, YardInsets, YardCrease } from '../oddYard/ui/YardLayout';
import { createPlay } from './Factory';
import { Play, PlayView } from './Play';
import { PlayStore } from './platform/PlayStore';
import { Playfield } from './ui/Playfield';

@Component
export struct PocketPage {
  @Prop gameId: string = '';
  @Prop @Watch('appearance') dark: boolean = false;
  @Prop @Watch('audioChanged') soundEnabled: boolean = true;
  @Prop @Watch('back') exitRequest: number = 0;
  @Prop collection: AchievementState;
  @Prop best: number = 0;
  exitToHub: () => void = () => {};
  updateSound: (v: boolean) => void = () => {};
  recordScore: (v: number) => void = () => {};
  report: (event: AchievementEvent) => Promise<boolean> = async () => false;

  private game: Play = createPlay('miniSudoku');
  private context: common.Context | undefined = undefined;
  private observer: YardWindow = new YardWindow();
  private audio: YardAudio = new YardAudio();
  private widthVp: number = 390;
  private heightVp: number = 844;
  private insets: YardInsets = { top: 24, bottom: 20, left: 0, right: 0 };
  private folds: YardCrease[] = [];
  private timer: number = -1;
  private lastTick: number = 0;
  private lastSave: number = 0;
  private revision: number = 0;
  private disposed: boolean = false;
  private settled: boolean = false;
  private writable: boolean = false;
  private exiting: boolean = false;
  @State layout: YardLayout = arrange(390, 844, this.insets);
  @State frame: PlayView = { pieces: [], keys: [], active: -1, status: '', note: '', level: 1,
    score: 0, steps: 0, end: 0, undo: false };
  @State mode: string = 'load';
  @State sending: boolean = false;
  @State reportFailed: boolean = false;
  @State failed: boolean = false;
  @State temporary: boolean = false;

  aboutToAppear(): void {
    this.game = createPlay(this.gameId);
    this.context = this.getUIContext().getHostContext() as common.Context;
    if (!this.context) {
      this.mode = 'error';
      return;
    }
    this.appearance();
    this.audioChanged();
    this.audio.init(this.context, 'gamesNext/pocket/audio/',
      ['tap','move','miss','win','pop','drum0','drum1','drum2','drum3']);
    this.observer.attach(this.context, (px: number): number => this.getUIContext().px2vp(px),
      (safe: YardInsets, bands: YardCrease[]) => {
        this.insets = safe;
        this.folds = bands;
        this.resize();
      }, () => this.pause());
    this.load();
  }

  aboutToDisappear(): void {
    this.stop();
    this.save();
    this.disposed = true;
    this.observer.release();
    this.audio.release();
  }

  private appearance(): void { this.observer.setDark(this.dark); }
  private audioChanged(): void { this.audio.setEnabled(this.soundEnabled); }

  private async load(): Promise<void> {
    if (!this.context) return;
    this.mode = 'load';
    try {
      const data = await PlayStore.read(this.context, this.gameId);
      if (this.disposed || this.exiting) return;
      if (data && !this.game.restore(data)) {
        this.mode = 'error';
        return;
      }
      this.writable = true;
      if (!data) {
        this.start(1);
      } else {
        this.frame = this.game.view();
        this.settled = this.frame.end !== 0;
        this.mode = this.settled ? 'result' : this.game.playing() ? 'pause' : '';
        if (this.settled && this.game.s.pendingAt > 0) this.publish();
      }
    } catch (_) {
      if (!this.disposed) this.mode = 'error';
    }
  }

  private save(): void {
    if (!this.writable || this.disposed || !this.context) return;
    const seq = ++this.revision;
    this.lastSave = Date.now();
    PlayStore.put(this.context, this.gameId, this.game.serialize()).then((saved: boolean) => {
      if (!this.disposed && this.revision === seq) this.failed = !saved;
    });
  }

  // Durably stage the result before reporting. A crash between the two writes
  // replays the same session, which the central service can safely acknowledge.
  private async publish(): Promise<void> {
    const ctx = this.context;
    if (this.sending || !this.writable || !ctx || !this.game.s.pendingAt) return;
    this.sending = true;
    this.reportFailed = false;
    const event = resultEvent(this.game);
    try {
      if (!await PlayStore.put(ctx, this.gameId, this.game.serialize()) || !await this.report(event)) {
        this.reportFailed = true;
        return;
      }
      this.game.s.pendingAt = 0;
      this.failed = !await PlayStore.put(ctx, this.gameId, this.game.serialize());
    } catch (_) {
      this.reportFailed = true;
    } finally {
      this.sending = false;
    }
  }

  private start(level: number, same: boolean = false): void {
    if (this.sending || this.reportFailed) return;
    this.stop();
    if (same) this.game.reset(level, this.game.s.seed);
    else this.game.reset(level);
    this.settled = false;
    this.frame = this.game.view();
    this.mode = '';
    this.save();
    this.runClock();
  }

  private stop(): void {
    if (this.timer >= 0) clearInterval(this.timer);
    this.timer = -1;
    this.audio.silence();
  }

  private runClock(): void {
    if (!this.game.playing() || this.timer >= 0 || this.mode || this.exiting || this.disposed) return;
    this.lastTick = Date.now();
    this.timer = setInterval(() => {
      if (this.disposed || this.mode || this.exiting) return;
      const now = Date.now();
      const delta = Math.min(.12, Math.max(0, (now - this.lastTick)/1000));
      this.lastTick = now;
      this.game.effect = '';
      const key = this.game.motionKey();
      this.game.tick(delta);
      if (key < 0 || this.game.effect || this.game.s.end || key !== this.game.motionKey() || !this.game.playing()) {
        this.refresh(false);
      }
    }, this.game.period);
  }

  private refresh(input: boolean): void {
    this.frame = this.game.view();
    if (this.frame.end && !this.settled) {
      this.stop();
      this.settled = true;
      this.mode = 'result';
      if (!this.temporary) {
        this.game.s.pendingAt = Date.now();
        this.recordScore(this.frame.score);
        this.publish();
      }
    } else {
      if (!this.game.playing() && this.timer >= 0) this.stop();
      if ((input && !this.game.realTime) || Date.now()-this.lastSave > 4000) this.save();
      this.runClock();
    }
    if (this.game.effect) this.audio.play(this.game.effect);
    this.game.effect = '';
  }

  private pause(): void {
    if (!this.mode) {
      this.mode = 'pause';
      this.stop();
      this.save();
    }
  }

  private close(): void {
    if (this.exiting) return;
    this.exiting = true;
    this.stop();
    this.save();
    this.exitToHub();
  }

  private back(): void {
    if (this.mode === 'help') this.resume();
    else this.close();
  }

  private resume(): void {
    this.mode = '';
    this.runClock();
  }

  private press(i: number): void {
    if (this.mode || this.exiting) return;
    this.game.press(i);
    this.refresh(true);
  }

  private glide(x: number, y: number, first: boolean): void {
    if (this.mode || this.exiting) return;
    this.game.drag(x, y, first);
    this.refresh(!this.game.realTime);
  }

  private resize(): void {
    const next = arrange(this.widthVp, this.heightVp, this.insets, this.folds);
    if (JSON.stringify(next) === JSON.stringify(this.layout)) return;
    if (this.game.playing()) this.pause();
    this.layout = next;
  }

  private rail(): number { return Math.min(550, this.layout.rail.width - 24); }
  private title(): string { return moduleById(this.gameId).title; }

  @Builder
  Header() {
    Row({ space: 7 }) {
      RoundButton({ icon: 'back', name: '返回大厅', dark: this.dark, press: () => this.close() })
      if (this.rail() >= 320) {
        Image($rawfile(gameLogoPath(this.gameId))).width(35).height(35).accessibilityLevel('no')
      }
      Text(this.title()).fontColor(P.pine(this.dark)).fontWeight(FontWeight.Bold)
        .maxLines(1).minFontSize(14).maxFontSize(22).layoutWeight(1)
      RoundButton({ icon: this.soundEnabled ? 'sound' : 'mute', dark: this.dark,
        name: this.soundEnabled ? '关闭音效' : '开启音效', press: () => this.updateSound(!this.soundEnabled) })
      RoundButton({ icon: 'pause', name: '暂停', dark: this.dark, press: () => this.pause() })
    }.height(54).width('100%')
  }

  @Builder
  Info() {
    Column({ space: 6 }) {
      Row() {
        Text(this.game.realTime ? '本局 ' + this.frame.score : '第 ' + this.frame.level + ' 局')
          .fontSize(14).fontWeight(FontWeight.Medium).fontColor(P.pine(this.dark))
        Blank()
        Text('最佳 ' + this.best).fontSize(14).fontColor(P.amber(this.dark))
      }.width('100%')
      Text(this.frame.status).width('100%').fontColor(P.ink(this.dark)).fontWeight(FontWeight.Bold)
        .maxLines(1).minFontSize(13).maxFontSize(21)
      Text(moduleById(this.gameId).subtitle).width('100%').fontColor(P.soft(this.dark)).maxLines(2)
        .minFontSize(12).maxFontSize(15)
    }.justifyContent(FlexAlign.Center).padding({ left: 14, right: 14 })
      .backgroundColor(P.fern(this.dark)).borderRadius(19).width('100%').height(this.layout.goal)
  }

  @Builder
  Field() {
    Playfield({ view: this.frame, edge: this.layout.puzzle.width, dark: this.dark, landscape: this.game.scene,
      dragInput: this.game.gesture, press: (i: number) => this.press(i),
      glide: (x: number, y: number, first: boolean) => this.glide(x,y,first) })
  }

  @Builder
  Tools() {
    Column({ space: 6 }) {
      if (this.frame.keys.length > 0) {
        Row({ space: this.frame.keys.length > 5 ? 3 : 6 }) {
          ForEach(this.frame.keys, (key: string, k: number) => {
            Button(key, { type: ButtonType.Normal }).layoutWeight(1).height(46).padding(0)
              .fontSize(16).fontWeight(FontWeight.Medium).fontColor(k === this.frame.active ? '#382E20' : '#FFFCF3')
              .backgroundColor(k === this.frame.active ? '#FFCF73' : '#37745D').borderRadius(14)
              .onClick(() => this.press(-1-k))
          }, (key: string, k: number) => k + key)
        }.height(46).width('100%')
      }
      Text(this.failed ? '存档失败，点此重试' : this.frame.note ||
        (this.temporary ? '临时游玩，不覆盖原存档' : this.game.help.split('。')[0]))
        .width('100%').layoutWeight(1).maxLines(2).minFontSize(11).maxFontSize(14)
        .textAlign(TextAlign.Center).fontColor(this.failed ? P.amber(this.dark) : P.soft(this.dark))
        .onClick(() => { if (this.failed) this.save(); })
      Row({ space: 8 }) {
        YardButton({ dark: this.dark, label: '玩法', icon: 'book', compact: this.rail() < 320,
          press: () => { this.pause(); this.mode = 'help'; } }).layoutWeight(1)
        YardButton({ dark: this.dark, label: '重来', icon: 'retry', compact: this.rail() < 320,
          press: () => this.start(this.frame.level, true) }).layoutWeight(1)
        if (this.game.allowUndo && !this.game.realTime) {
          YardButton({ dark: this.dark, label: '撤销', color: 'gold', compact: this.rail() < 320,
            press: () => { if (this.game.undo()) this.refresh(true); } })
            .layoutWeight(1).enabled(this.frame.undo).opacity(this.frame.undo ? 1 : .55)
        } else {
          YardButton({ dark: this.dark, label: '换局', color: 'gold', compact: this.rail() < 320,
            press: () => this.start(this.frame.level) }).layoutWeight(1)
        }
      }.width('100%').height(48)
    }.width('100%').height(this.layout.controls)
  }

  @Builder
  Sheet() {
    Stack() {
      Scroll() {
        Column({ space: 13 }) {
          Image($rawfile(gameLogoPath(this.gameId))).width(68).height(68)
          Text(this.mode === 'result' ? (this.frame.end === 1 ? '挑战成功' : '本局结束') :
            this.mode === 'error' ? '暂时读不到存档' : this.mode === 'pause' ? '休息一下' : this.title())
            .fontSize(23).fontWeight(FontWeight.Bold).fontColor(P.ink(this.dark))
          if (this.mode === 'load') {
            LoadingProgress().width(36).height(36).color(P.pine(this.dark))
          } else if (this.mode === 'error') {
            YardButton({ dark: this.dark, label: '重新读取', press: () => this.load() })
            YardButton({ dark: this.dark, label: '临时游玩，不覆盖原存档',
              press: () => { this.temporary = true; this.start(1); } })
          } else {
            Text(this.mode === 'result' ? this.frame.note : this.game.help).width('100%')
              .fontSize(15).lineHeight(24).fontColor(P.soft(this.dark))
            if (this.mode === 'result') {
              Text('得分 ' + this.frame.score + '    ·    最佳 ' + Math.max(this.best, this.frame.score))
                .fontSize(17).fontWeight(FontWeight.Medium).fontColor(P.pine(this.dark))
              YardButton({ dark: this.dark, label: this.frame.end === 1 ? '下一局' : '再试一次',
                color: 'pine', press: () => this.start(this.frame.level + (this.frame.end === 1 ? 1 : 0), this.frame.end !== 1) }).enabled(!this.sending && !this.reportFailed)
            } else {
              YardButton({ dark: this.dark, label: '继续游戏', color: 'pine', press: () => this.resume() })
            }
            YardButton({ dark: this.dark, label: '换一局', icon: 'retry', press: () => this.start(this.frame.level) }).enabled(!this.sending && !this.reportFailed)
          }
          if (this.sending) {
            Text('正在记录本局…').fontSize(13).fontColor(P.soft(this.dark))
          } else if (this.reportFailed) {
            YardButton({ dark: this.dark, label: '成就待保存，点此重试', press: () => this.publish() })
          }
          if (this.failed) {
            YardButton({ dark: this.dark, label: '存档失败，重试保存', press: () => this.save() })
          }
          YardButton({ dark: this.dark, label: '返回大厅', icon: 'back', press: () => this.close() })
          if (this.mode !== 'load' && this.mode !== 'error') {
            PocketMedals({ collection: this.collection, dark: this.dark, gameId: this.gameId })
          }
        }.width('100%').padding(18)
      }.width(Math.min(390, this.layout.pane.width - 18)).constraintSize({ maxHeight: this.layout.pane.height - 18 })
        .backgroundColor(P.paper(this.dark)).borderRadius(24).clip(true)
    }.width(this.layout.pane.width).height(this.layout.pane.height)
      .position({ x: this.layout.pane.x, y: this.layout.pane.y })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($rawfile(P.art('sprig'))).width(102).height(134).opacity(.18).position({ x: -22, y: -34 })
      if (this.layout.small) {
        Column({ space: 10 }) {
          Text('请展开屏幕或放大窗口').fontSize(14).fontColor(P.ink(this.dark))
          RoundButton({ dark: this.dark, icon: 'back', name: '返回大厅', press: () => this.close() })
        }.width(this.layout.pane.width).height(this.layout.pane.height).justifyContent(FlexAlign.Center)
          .position({ x: this.layout.pane.x, y: this.layout.pane.y })
      } else {
        Stack({ alignContent: Alignment.TopStart }) {
          if (this.layout.album.width > 0) {
            Column({ space: 14 }) {
              Image($rawfile(gameLogoPath(this.gameId))).width(76).height(76)
              Text(this.title()).fontColor(P.pine(this.dark)).fontSize(20).fontWeight(FontWeight.Bold)
              Text(this.game.help).fontSize(14).lineHeight(22).fontColor(P.soft(this.dark))
            }.width(this.layout.album.width).height(this.layout.album.height).padding(16)
              .justifyContent(FlexAlign.Center).position({ x: this.layout.album.x, y: this.layout.album.y })
          }
          if (this.layout.wide) {
            Stack() { this.Field() }.width(this.layout.puzzle.width).height(this.layout.puzzle.height)
              .position({ x: this.layout.puzzle.x, y: this.layout.puzzle.y })
          }
          Scroll() {
            Column({ space: this.layout.gap }) {
              this.Header()
              this.Info()
              if (!this.layout.wide) {
                this.Field()
              }
              this.Tools()
            }.width(this.rail()).height(Math.max(this.layout.content, this.layout.rail.height)).justifyContent(FlexAlign.Center)
          }.width(this.layout.rail.width).height(this.layout.rail.height)
            .position({ x: this.layout.rail.x, y: this.layout.rail.y }).scrollBar(BarState.Off)
            .enableScrollInteraction(this.layout.content > this.layout.rail.height).edgeEffect(EdgeEffect.None)
        }.width('100%').height('100%').enabled(!this.mode)
          .accessibilityLevel(this.mode ? 'no-hide-descendants' : 'auto')
        if (this.mode) {
          Stack({ alignContent: Alignment.TopStart }) { this.Sheet() }
            .width('100%').height('100%').backgroundColor('#89313A31')
        }
      }
    }.width('100%').height('100%').backgroundColor(P.paper(this.dark))
      .onAreaChange((_old: Area, area: Area) => {
        this.widthVp = Number(area.width);
        this.heightVp = Number(area.height);
        this.observer.measure();
        this.resize();
      })
  }
}
