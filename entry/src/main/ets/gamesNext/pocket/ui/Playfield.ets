import { Piece, PlayView, series } from '../Play';
import { P } from '../../oddYard/ui/Palette';

const DAY: string[] = ['#00000000','#FFFCF3','#FFCE66','#A8DEB5','#DFE7CC','#F6B4A0',
  '#FA9778','#7ECED7','#FFDB71','#A7D785','#D1B7F4','#F9B7CF','#5C7764','#865941','#324740','#FFFFFF'];
const NIGHT: string[] = ['#00000000','#344A40','#F8CA72','#49725D','#243930','#8C514A',
  '#EB907B','#6BC2CE','#F1CA6A','#92C87B','#C6A9EA','#EDACC4','#557964','#77563E','#1C2926','#FFF6E1'];

function artwork(key: string): string {
  if (key.startsWith('+')) return 'gamesNext/pocket/art/' + key.slice(1) + '.svg';
  return P.art(key);
}

@Component
export struct Playfield {
  @Prop view: PlayView;
  @Prop @Watch('cancelInput') edge: number;
  @Prop dark: boolean;
  @Prop landscape: string;
  @Prop dragInput: boolean;
  press: (i: number) => void = () => {};
  glide: (x: number, y: number, initial: boolean) => void = () => {};
  private held: boolean = false;
  private lastX: number = -1;
  private lastY: number = -1;

  private cancelInput(): void {
    this.held = false;
    this.lastX = -1;
    this.lastY = -1;
  }

  private getPiece(i: number): Piece {
    if (i < this.view.pieces.length) return this.view.pieces[i];
    return { action: -1, x: 0, y: 0, w: 0, h: 0, image: '', label: '', tone: 0, font: 0, angle: 0 };
  }

  private vpFor(v: number): number {
    return v * this.edge / 360;
  }

  private textColor(t: number): string {
    if (t === 2 || (t >= 6 && t <= 11) || t === 15) return '#332C21';
    if (t >= 12) return '#FFF8DD';
    return P.ink(this.dark);
  }

  private touch(e: TouchEvent): void {
    if (!this.dragInput || e.type === TouchType.Up || e.type === TouchType.Cancel || e.touches.length !== 1) {
      this.cancelInput();
      return;
    }
    if (e.type === TouchType.Down) this.held = true;
    if (!this.held) return;
    const x = e.touches[0].x * 360 / this.edge;
    const y = e.touches[0].y * 360 / this.edge;
    if (Math.abs(x - this.lastX) < 1 && Math.abs(y - this.lastY) < 1 && e.type !== TouchType.Down) return;
    this.lastX = x;
    this.lastY = y;
    this.glide(x, y, e.type === TouchType.Down);
  }

  @Builder
  Unit(i: number) {
    Stack() {
      if (this.getPiece(i).image.length > 0) {
        Image($rawfile(artwork(this.getPiece(i).image)))
          .width('100%').height('100%').objectFit(ImageFit.Contain).draggable(false)
          .rotate({ angle: this.getPiece(i).angle }).accessibilityLevel('no')
      }
      if (this.getPiece(i).label.length > 0) {
        Text(this.getPiece(i).label).fontWeight(FontWeight.Bold)
          .fontSize(this.vpFor(this.getPiece(i).font)).maxFontSize(this.vpFor(this.getPiece(i).font))
          .minFontSize(this.vpFor(Math.min(11, this.getPiece(i).font)))
          .fontColor(this.textColor(this.getPiece(i).tone)).maxLines(1).textAlign(TextAlign.Center)
          .width('98%')
      }
    }.width(this.vpFor(this.getPiece(i).w)).height(this.vpFor(this.getPiece(i).h))
      .backgroundColor((this.dark ? NIGHT : DAY)[this.getPiece(i).tone])
      .borderRadius(this.vpFor(Math.min(13, this.getPiece(i).w/4, this.getPiece(i).h/4)))
      .position({ x: this.vpFor(this.getPiece(i).x), y: this.vpFor(this.getPiece(i).y) })
      .hitTestBehavior(this.getPiece(i).action < 0 || this.dragInput ? HitTestMode.None : HitTestMode.Default)
      .onClick(() => {
        if (this.getPiece(i).action >= 0 && !this.dragInput) this.press(this.getPiece(i).action);
      })
      .accessibilityText(this.getPiece(i).label || '位置 ' + (this.getPiece(i).action + 1))
      .accessibilityLevel(this.getPiece(i).action < 0 ? 'no' : 'auto')
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.landscape.length) {
        Image($rawfile(P.art((this.dark ? 'night' : 'scene') + this.landscape)))
          .width('100%').height('100%').draggable(false).hitTestBehavior(HitTestMode.None)
      }
      ForEach(series(this.view.pieces.length), (n: number) => {
        this.Unit(n)
      }, (n: number) => n.toString())
    }.width(this.edge).height(this.edge)
      .backgroundColor(this.dark ? '#20362F' : '#E3EACF')
      .border({ width: 1.5, color: this.dark ? '#607762' : '#C4D5AB', radius: 22 })
      .borderRadius(22).clip(true)
      .shadow({ radius: 10, offsetY: 4, color: '#22403418' })
      .onTouch((e: TouchEvent) => this.touch(e))
  }
}
