import { AchievementState } from '../../../shell/AchievementModule';
import { gameLogoPath, moduleById } from '../../../shell/GameRegistry';
import { P } from '../../oddYard/ui/Palette';
import { RoundButton, YardButton } from '../../oddYard/ui/Buttons';
import { YardRect } from '../../oddYard/ui/YardLayout';
import { PlayView } from '../Play';
import { PanelBounds, panelBounds } from './PanelLayout';
import { PocketMedals } from './PocketMedals';
import { strategy } from './Strategy';

@Component
export struct PocketSheet {
  @Prop mode: string;
  @Prop gameId: string;
  @Prop pane: YardRect;
  @Prop view: PlayView;
  @Prop collection: AchievementState;
  @Prop best: number;
  @Prop help: string;
  @Prop dark: boolean;
  @Prop busy: boolean;
  @Prop failure: boolean;
  @Prop temporary: boolean;
  @State private section: string = '';
  @State private guideHeight: number = 210;
  @State private medalsHeight: number = 238;
  command: (action: string) => void = () => {};

  aboutToAppear(): void {
    this.section = this.mode === 'help' ? 'guide' : '';
  }

  private box(): PanelBounds {
    return panelBounds(this.pane, this.section.length > 0,
      this.section === 'medals' ? this.medalsHeight : this.guideHeight);
  }

  private heading(): string {
    if (this.section === 'guide') return '玩法与技巧';
    if (this.section === 'medals') return '我的成就  ' + this.earned() + ' / 3';
    if (this.mode === 'result') return this.view.end === 1 ? '挑战成功' : '本局结束';
    if (this.mode === 'error') return '暂时读不到存档';
    return '休息一下';
  }

  private caption(): string {
    if (this.mode === 'result' && !this.section) {
      return '得分 ' + this.view.score + '    ·    最佳 ' + Math.max(this.best, this.view.score);
    }
    return moduleById(this.gameId).title + '  ·  第 ' + this.view.level + ' 局';
  }

  private primary(): string {
    if (this.failure) return '保存失败，重试';
    if (this.busy) return '正在记录…';
    if (this.mode === 'result') return this.view.end === 1 ? '下一局' : '再试一次';
    return '继续游戏';
  }

  private earned(): number {
    const prefix = this.gameId + '.';
    return this.collection.progresses.filter((p) => p.achievementId.startsWith(prefix) && p.unlockedAt > 0).length;
  }

  @Builder
  Header() {
    Row({ space: 11 }) {
      Image($rawfile(gameLogoPath(this.gameId))).width(this.box().heading).height(this.box().heading)
        .objectFit(ImageFit.Contain).accessibilityLevel('no')
      Column({ space: 3 }) {
        Text(this.heading()).fontWeight(FontWeight.Bold).fontColor(P.ink(this.dark))
          .maxFontSize(this.box().heading > 50 ? 23 : 18).minFontSize(13).maxLines(1)
        Text(this.caption()).fontColor(P.soft(this.dark)).maxFontSize(13).minFontSize(10).maxLines(1)
      }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      if (this.section) {
        RoundButton({ icon: 'close', dark: this.dark, name: '关闭详情', press: () => { this.section = ''; } })
      }
    }.width('100%').height(this.box().heading)
  }

  @Builder
  Details() {
    Scroll() {
      Column({ space: 12 }) {
        if (this.section === 'medals') {
          PocketMedals({ collection: this.collection, dark: this.dark, gameId: this.gameId })
        } else {
          Text(moduleById(this.gameId).subtitle).fontWeight(FontWeight.Bold).fontColor(P.pine(this.dark))
            .width('100%').fontSize(17).lineHeight(24)
          Text(this.help).fontColor(P.ink(this.dark)).fontSize(15).lineHeight(24).width('100%')
          Column({ space: 6 }) {
            Text('小窍门').fontWeight(FontWeight.Medium).fontColor(P.pine(this.dark)).fontSize(14).width('100%')
            Text(strategy(this.gameId)).fontColor(P.ink(this.dark)).fontSize(14).lineHeight(21).width('100%')
          }.width('100%').padding(12).backgroundColor(P.fern(this.dark)).borderRadius(15)
          if (this.mode === 'result') {
            Text(this.view.note).fontSize(14).fontColor(P.soft(this.dark)).width('100%')
          }
        }
      }.width('100%').padding({ right: 5, bottom: 4 })
        .onAreaChange((_previous: Area, current: Area) => {
          const measured = Math.ceil(Number(current.height));
          if (measured < 1 || !Number.isFinite(measured)) return;
          if (this.section === 'medals') this.medalsHeight = measured;
          else if (this.section === 'guide') this.guideHeight = measured;
        })
    }.width('100%').height(this.box().details).align(Alignment.Top).scrollBar(BarState.On).edgeEffect(EdgeEffect.None)
    YardButton({ label: this.mode === 'result' ? '返回结算' : '继续游戏', dark: this.dark, color: 'pine',
      press: () => { if (this.mode === 'result') this.section = ''; else this.command('continue'); } })
  }

  @Builder
  Actions() {
    if (this.box().summary > 0) {
      Text(this.temporary ? '临时游玩中，不会覆盖原存档。' :
        this.mode === 'result' ? this.view.note : this.view.status)
        .width('100%').height(this.box().summary).fontColor(P.soft(this.dark)).maxLines(2)
        .minFontSize(11).maxFontSize(15).textAlign(TextAlign.Center)
        .backgroundColor(P.fern(this.dark)).borderRadius(14).padding({ left: 8, right: 8 })
    }
    YardButton({ label: this.primary(), icon: 'next', color: 'pine', dark: this.dark,
      press: () => this.command(this.failure ? 'save' : this.mode === 'result' ? 'next' : 'continue') })
      .enabled(!this.busy)
    Row({ space: 9 }) {
      YardButton({ dark: this.dark, label: '换一局', icon: 'retry', compact: this.box().width < 310,
        press: () => this.command('new') }).layoutWeight(1).enabled(!this.busy && !this.failure)
      YardButton({ dark: this.dark, label: '返回大厅', icon: 'back', compact: this.box().width < 310,
        press: () => this.command('home') }).layoutWeight(1)
    }.width('100%').height(48)
    Row({ space: 8 }) {
      Button('玩法与技巧').fontSize(14).fontColor(P.pine(this.dark)).backgroundColor(Color.Transparent).padding(0)
        .layoutWeight(1).height(44).onClick(() => { this.section = 'guide'; })
      Divider().vertical(true).height(17).color(P.line(this.dark))
      Button('成就  ' + this.earned() + ' / 3').fontSize(14).fontColor(P.amber(this.dark))
        .backgroundColor(Color.Transparent).padding(0).layoutWeight(1).height(44)
        .onClick(() => { this.section = 'medals'; })
    }.width('100%').height(44)
  }

  build() {
    Column({ space: this.box().gap }) {
      if (this.mode === 'load') {
        LoadingProgress().width(42).height(42).color(P.pine(this.dark))
      } else {
        this.Header()
        if (this.mode === 'error') {
          YardButton({ dark: this.dark, label: '重新读取', color: 'pine', press: () => this.command('load') })
          YardButton({ dark: this.dark, label: '临时游玩，不覆盖原存档', press: () => this.command('guest') })
          YardButton({ dark: this.dark, label: '返回大厅', press: () => this.command('home') })
        } else if (this.section) {
          this.Details()
        } else {
          this.Actions()
        }
      }
    }.width(this.box().width).height(this.box().height).padding(this.box().padding)
      .backgroundColor(P.paper(this.dark)).borderRadius(24)
      .justifyContent(FlexAlign.Center).shadow({ radius: 28, color: '#3016241E', offsetY: 7 })
      .position({ x: this.box().x, y: this.box().y })
  }
}
