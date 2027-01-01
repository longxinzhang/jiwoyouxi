import { CASES, PLACES } from '../game/Cases';
import { YardGame, YardView } from '../game/YardGame';
import { YardButton, RoundButton } from './Buttons';
import { P } from './Palette';

@Component
export struct YardSheet {
  @Prop mode: string = '';
  @Prop frame: YardView = new YardGame().view();
  @Prop dark: boolean = false;
  @Prop boxWidth: number = 390;
  @Prop boxHeight: number = 750;
  @Prop failed: boolean = false;
  @State chapter: number = 0;
  command: (name: string) => void = () => {};
  go: (n: number) => void = () => {};

  aboutToAppear(): void {
    this.chapter = Math.floor(this.frame.stage / 6);
  }

  private locked(stage: number): boolean {
    return stage > 0 && this.frame.stamps[stage-1] === 0;
  }

  @Builder
  Heading(title: string) {
    Row() {
      Text(title).layoutWeight(1).fontSize(22).fontWeight(FontWeight.Bold).fontColor(P.ink(this.dark))
      RoundButton({ dark: this.dark, icon: 'close', name: '关闭', press: () => this.command('close') })
    }.width('100%')
  }

  @Builder
  Body(content: string) {
    Text(content).width('100%').fontSize(15).lineHeight(23).fontColor(P.soft(this.dark))
      .textAlign(TextAlign.Center)
  }

  @Builder
  CaseTile(n: number) {
    Column({ space: 4 }) {
      if (this.locked(n)) {
        Image($rawfile(P.icon('lock',this.dark))).width(23).height(23)
      } else if (this.frame.stamps[n] > 0) {
        Image($rawfile(P.art(this.frame.stamps[n] === 2 ? 'seal' : 'tick'))).width(30).height(30)
      } else {
        Image($rawfile(P.art('detective'))).width(32).height(32)
      }
      Text('第 ' + (n + 1) + ' 关').fontSize(14).fontWeight(FontWeight.Medium).fontColor(P.ink(this.dark))
    }.layoutWeight(1).height(88).justifyContent(FlexAlign.Center)
      .backgroundColor(this.frame.stage === n ? P.fern(this.dark) : P.tile(this.dark)).borderRadius(18)
      .border({ width: 1.5, radius: 18, color: this.frame.stage === n ? P.pine(this.dark) : P.line(this.dark) })
      .opacity(this.locked(n) ? .52 : 1).enabled(!this.locked(n))
      .accessibilityGroup(true).accessibilityText('第' + (n + 1) + '关 ' + CASES[n].title +
        (this.locked(n) ? ' 未解锁' : this.frame.stamps[n] > 0 ? ' 已完成' : ''))
      .onClick(() => this.go(n))
  }

  @Builder
  Book() {
    this.Heading('侦探手账')
    Row({ space: 5 }) {
      ForEach([0, 1, 2], (i: number) => {
        Text(PLACES[i]).fontSize(14).fontWeight(FontWeight.Medium).layoutWeight(1).height(44)
          .textAlign(TextAlign.Center).fontColor(i === this.chapter ? '#FFF8E4' : P.soft(this.dark))
          .backgroundColor(i === this.chapter ? '#376F57' : P.tile(this.dark)).borderRadius(14)
          .onClick(() => { this.chapter = i; })
      })
    }.width('100%')
    // Chapter identity owns its six tiles. Numeric builder parameters are captured
    // when a row mounts, so rewiring the tab colour alone cannot change tap targets.
    ForEach([this.chapter], (part: number) => {
      Column({ space: 14 }) {
        Row({ space: 8 }) {
          this.CaseTile(part * 6)
          this.CaseTile(part * 6 + 1)
          this.CaseTile(part * 6 + 2)
        }.width('100%')
        Row({ space: 8 }) {
          this.CaseTile(part * 6 + 3)
          this.CaseTile(part * 6 + 4)
          this.CaseTile(part * 6 + 5)
        }.width('100%')
      }.width('100%')
    }, (part: number): string => 'chapter-' + part)
    this.Body('已解开 ' + this.frame.progress + ' / ' + CASES.length + ' 关   ·   金章 ' +
      this.frame.stamps.filter((v: number) => v === 2).length + ' 枚')
    this.Body('无提示通关得金章。换关会重置本题操作，已得印章保留。')
  }

  @Builder
  Pause() {
    this.Heading('歇一会儿')
    Image($rawfile(P.art('detective'))).width(102).height(102)
    this.Body('第 ' + (this.frame.stage + 1) + ' 关  ·  ' + CASES[this.frame.stage].title)
    YardButton({ label: '继续观察', icon: 'next', color: 'pine', dark: this.dark, press: () => this.command('close') })
    YardButton({ label: '怎么玩', icon: 'hint', dark: this.dark, press: () => this.command('help') })
    YardButton({ label: '侦探手账', icon: 'book', dark: this.dark, press: () => this.command('book') })
    YardButton({ label: '返回大厅', icon: 'back', dark: this.dark, press: () => this.command('home') })
  }

  @Builder
  Help() {
    this.Heading('怎么玩')
    this.Body('读一读每关的问题，点出小院里反常的地方。有时要找好几个，选对的位置会打勾。')
    this.Body('出现绿色操作键时，试着改变场景。比较前后的不同，记忆关可以反复播放。声响都有画面线索。')
    this.Body('第一次点提示会得到线索，再点会圈出一步。重来会还原当前题，手账里可以重新挑战已解开的题。')
    this.Body('每次操作自动保存在本机。无提示解开就能获得金章。')
    YardButton({ label: '知道了', color: 'pine', dark: this.dark, press: () => this.command('close') })
  }

  @Builder
  Win() {
    Image($rawfile(P.art(this.frame.hints === 0 ? 'seal' : 'tick'))).width(90).height(90)
    Text(this.frame.stage === CASES.length - 1 ? '小院的谜都解开了！' : '发现啦！')
      .fontSize(26).fontWeight(FontWeight.Bold).fontColor(P.ink(this.dark))
    this.Body(CASES[this.frame.stage].reveal)
    Row({ space: 8 }) {
      Text(this.frame.hints === 0 ? '无提示金章' : '收获印章').fontColor(P.amber(this.dark)).fontSize(14)
      Text('·    ' + this.frame.progress + ' / ' + CASES.length + ' 关').fontSize(14).fontColor(P.soft(this.dark))
    }.height(30)
    if (this.frame.stage < CASES.length - 1) {
      YardButton({ label: '下一关', icon: 'next', color: 'pine', dark: this.dark, press: () => this.command('next') })
    } else {
      YardButton({ label: '查看全部印章', icon: 'book', color: 'pine', dark: this.dark, press: () => this.command('book') })
    }
    Row({ space: 10 }) {
      YardButton({ label: '再玩一次', icon: 'retry', dark: this.dark, compact: true,
        press: () => this.command('replay') }).layoutWeight(1)
      if (this.frame.stage < CASES.length - 1) {
        YardButton({ label: '手账', icon: 'book', dark: this.dark, compact: true,
          press: () => this.command('book') }).layoutWeight(1)
      } else {
        YardButton({ label: '从头游玩', dark: this.dark, compact: true,
          press: () => this.go(0) }).layoutWeight(1)
      }
    }.width('100%')
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 14 }) {
          if (this.mode === 'win') {
            this.Win()
          } else if (this.mode === 'book') {
            this.Book()
          } else if (this.mode === 'help') {
            this.Help()
          } else if (this.mode === 'pause') {
            this.Pause()
          } else if (this.mode === 'error') {
            this.Body('没有读到完整的手账。可以重试，也可以临时游玩，原存档会保留。')
            YardButton({ label: '重新读取', color: 'pine', dark: this.dark, press: () => this.command('load') })
            YardButton({ label: '暂不存档', dark: this.dark, press: () => this.command('guest') })
          } else {
            LoadingProgress().width(36).height(36).color(P.pine(this.dark))
          }
          if (this.mode === 'win' || this.mode === 'error') {
            YardButton({ label: '返回大厅', icon: 'back', dark: this.dark, press: () => this.command('home') })
          }
          if (this.failed) {
            YardButton({ label: '保存失败，点此重试', dark: this.dark, press: () => this.command('save') })
          }
        }.width('100%').padding(Math.min(22, this.boxWidth * .05))
      }.width(Math.min(414, Math.max(80, this.boxWidth - 24)))
        .constraintSize({ maxHeight: Math.max(80, this.boxHeight - 24) })
        .backgroundColor(P.paper(this.dark)).borderRadius(27).clip(true)
        .edgeEffect(EdgeEffect.None).scrollBar(BarState.Auto)
    }.width(this.boxWidth).height(this.boxHeight)
  }
}
