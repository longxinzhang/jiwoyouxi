import { CASES } from '../game/Cases';
import { YardGame, YardView } from '../game/YardGame';
import { P } from './Palette';

@Component
export struct YardBoard {
  @Prop frame: YardView = new YardGame().view();
  @Prop dark: boolean = false;
  @Prop edge: number = 338;
  choose: (index: number) => void = () => {};

  private pitch(): number {
    return this.edge * .832 / CASES[this.frame.stage].size;
  }

  private picked(i: number): boolean { return this.frame.picked.includes(i); }
  private highlighted(i: number): boolean {
    return this.frame.focus === i || this.frame.mistake === i || this.picked(i);
  }

  private backdrop(): string {
    const prefix = this.dark ? 'night' : 'scene';
    const id = CASES[this.frame.stage].id;
    if (id === 'home' && this.frame.phase < 2) {
      return P.art(prefix + (this.frame.phase === 0 ? '_dawn' : '_day'));
    }
    if (id === 'sprout' && this.frame.phase === 1) {
      return P.art(prefix + '_rain');
    }
    if (id === 'tide' && this.frame.phase === 1) {
      return P.art(prefix + '_sand');
    }
    return P.art(prefix + Math.floor(this.frame.stage / 6));
  }

  private label(i: number): string {
    const n = CASES[this.frame.stage].size;
    return '第' + (Math.floor(i/n)+1) + '行第' + (i%n+1) + '列' +
      (this.picked(i) ? '，已选' : this.frame.focus === i ? '，提示位置' : '');
  }

  @Builder
  Tile(i: number) {
    Stack({ alignContent: Alignment.Center }) {
      Image($rawfile(P.art(this.frame.images[i]))).objectFit(ImageFit.Contain)
        .width('95%').height('95%').draggable(false).syncLoad(true).accessibilityLevel('no')
        .scale({ x: this.picked(i) ? .88 : 1, y: this.picked(i) ? .88 : 1 })
        .rotate({ angle: this.frame.mistake === i ? -11 : 0 })
        .animation({ duration: 180, curve: Curve.EaseOut })
      if (this.picked(i)) {
        Image($rawfile(P.art('tick'))).width('28%').height('28%')
          .position({ x: '68%', y: '68%' }).draggable(false).accessibilityLevel('no')
      }
      if (this.frame.badges[i] > 0) {
        Text(this.frame.badges[i].toString()).fontWeight(FontWeight.Bold)
          .fontSize(Math.min(23, this.pitch()*.22)).fontColor('#FFF9E6')
          .backgroundColor('#275B48').width('36%').height('36%').borderRadius(80).textAlign(TextAlign.Center)
          .position({ x: '64%', y: '0%' })
      }
    }.width(this.pitch()).height(this.pitch()).borderRadius(this.pitch() * .40)
      .border({ width: this.highlighted(i) ? 2.5 : 0, radius: this.pitch() * .40,
        color: this.frame.mistake === i ? '#AE3933' : this.picked(i) ? '#F9FBE6' : '#FFAC27' })
      .backgroundColor(this.frame.focus === i ? '#B4FFF5BF' : this.picked(i) ? '#80457D55' : Color.Transparent)
      .position({ x: this.edge*.084 + (i % CASES[this.frame.stage].size) * this.pitch(),
        y: this.edge*.144 + Math.floor(i / CASES[this.frame.stage].size) * this.pitch() })
      .accessibilityGroup(true).accessibilityText(this.label(i)).focusable(true)
      .onClick(() => this.choose(i))
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($rawfile(this.backdrop())).width('100%').height('100%').objectFit(ImageFit.Fill)
        .draggable(false).accessibilityLevel('no')
      ForEach(this.frame.images.map((_name: string, i: number): number => i), (idx: number) => {
        this.Tile(idx)
      }, (idx: number): string => idx.toString())
    }.width(this.edge).height(this.edge).clip(true).borderRadius(28)
      .backgroundColor(P.fern(this.dark)).border({ width: 2, radius: 28, color: this.dark ? '#648277' : '#BDD3AB' })
      .shadow({ radius: 14, color: '#24435738', offsetY: 6 })
  }
}
