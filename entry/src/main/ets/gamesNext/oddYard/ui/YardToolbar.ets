import { P } from './Palette';

@Component
struct ToolKey {
  @Prop name: string = 'book';
  @Prop title: string = '';
  @Prop dark: boolean = false;
  @Prop available: boolean = true;
  @Prop compact: boolean = false;
  @Prop heightVp: number = 52;
  @State down: boolean = false;
  invoke: (name: string) => void = () => {};

  private top(): string {
    if (this.name === 'hint') {
      return this.dark ? '#FFDA8E' : '#FFDF8C';
    }
    return this.dark ? '#34463C' : '#FFFEF8';
  }

  private bottom(): string {
    if (this.name === 'hint') {
      return this.dark ? '#EFB656' : '#FFC859';
    }
    return this.dark ? '#293730' : '#FFF9EB';
  }

  private edge(): string {
    if (this.name === 'hint') {
      return this.dark ? '#F5CA74' : '#DFA746';
    }
    return this.dark ? '#536B5C' : '#D6DCC1';
  }

  build() {
    Button({ type: ButtonType.Normal, stateEffect: false }) {
      Row({ space: this.compact ? 4 : 7 }) {
        Image($rawfile(P.art('key_' + this.name + (this.dark ? '_dark' : ''))))
          .width(this.compact ? 22 : 25).height(this.compact ? 22 : 25)
          .draggable(false).objectFit(ImageFit.Contain).accessibilityLevel('no')
        Text(this.title).fontSize(this.compact ? 14 : 16).fontWeight(FontWeight.Bold)
          .minFontSize(12).maxFontSize(this.compact ? 14 : 16).maxLines(1)
          .fontColor(this.name === 'hint' ? '#533519' : P.ink(this.dark))
      }.width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(VerticalAlign.Center)
    }.width('100%').height(this.heightVp).padding({ left: 2, right: 2, bottom: 1 })
      .backgroundColor(this.top())
      .linearGradient({ angle: 180, colors: [[this.top(), 0], [this.bottom(), 1]] })
      .border({ width: { top: 1, left: 1, right: 1, bottom: 2 }, color: this.edge(), radius: 17 })
      .borderRadius(17)
      .shadow({ offsetY: this.down ? 0 : 2, radius: this.down ? 1 : 4, color: this.dark ? '#33000000' : '#166A4B27' })
      .scale({ x: this.down ? .963 : 1, y: this.down ? .963 : 1 }).translate({ y: this.down ? 2 : 0 })
      .animation({ duration: this.down ? 65 : 135, curve: Curve.EaseOut })
      .opacity(this.available ? 1 : .5).enabled(this.available)
      .id('yard-' + this.name).accessibilityText(this.title)
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.down = true;
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.down = false;
        }
      })
      .onClick(() => {
        this.down = false;
        if (this.available) {
          this.invoke(this.name);
        }
      })
  }
}

@Component
export struct YardToolbar {
  @Prop widthVp: number = 340;
  @Prop heightVp: number = 52;
  @Prop dark: boolean = false;
  @Prop previewing: boolean = false;
  invoke: (name: string) => void = () => {};

  build() {
    Row({ space: this.widthVp < 312 ? 7 : 10 }) {
      ForEach(['book', 'retry', 'hint'], (key: string, index: number) => {
        ToolKey({ name: key, title: ['手账', '重来', '提示'][index], dark: this.dark, heightVp: this.heightVp,
          compact: this.widthVp < 312, available: key !== 'hint' || !this.previewing,
          invoke: (name: string) => this.invoke(name) }).layoutWeight(1)
      }, (key: string) => key)
    }.width('100%').height(this.heightVp)
  }
}
