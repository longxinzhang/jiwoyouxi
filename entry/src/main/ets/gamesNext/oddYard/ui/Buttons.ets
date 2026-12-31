import { P } from './Palette';

@Component
export struct RoundButton {
  @Prop icon: string = 'pause';
  @Prop name: string = '';
  @Prop dark: boolean = false;
  press: () => void = () => {};

  build() {
    Button({ type: ButtonType.Circle }) {
      Image($rawfile(P.icon(this.icon, this.dark))).width(24).height(24).draggable(false)
    }.width(44).height(44).backgroundColor(P.tile(this.dark))
      .border({ color: P.line(this.dark), width: 1, radius: 22 }).accessibilityText(this.name)
      .onClick(() => this.press())
  }
}

@Component
export struct YardButton {
  @Prop icon: string = '';
  @Prop label: string = '';
  @Prop color: string = 'paper';
  @Prop dark: boolean = false;
  @Prop compact: boolean = false;
  press: () => void = () => {};

  build() {
    Button({ type: ButtonType.Normal }) {
      Row({ space: this.compact ? 3 : 7 }) {
        if (this.icon !== '') {
          Image($rawfile(P.icon(this.icon, this.color === 'pine' || (this.dark && this.color === 'paper'))))
            .width(this.compact ? 19 : 23).height(this.compact ? 19 : 23).draggable(false)
        }
        Text(this.label).fontColor(this.color === 'pine' ? '#FFFBE7' :
          this.color === 'gold' ? '#563918' : P.ink(this.dark))
          .fontSize(this.compact ? 14 : 16).fontWeight(FontWeight.Medium)
          .maxLines(1).minFontSize(11).maxFontSize(this.compact ? 14 : 16)
      }.width('100%').height('100%').justifyContent(FlexAlign.Center)
    }.width('100%').height(48).padding(0).borderRadius(17)
      .backgroundColor(this.color === 'pine' ? '#376F57' : this.color === 'gold' ? '#FFD375' : P.tile(this.dark))
      .border({ color: this.color === 'pine' ? '#437C61' : this.color === 'gold' ? '#E6B85A' : P.line(this.dark), width: 1, radius: 17 })
      .shadow({ color: this.dark ? '#28000000' : '#1A704923', radius: 5, offsetY: 3 })
      .accessibilityText(this.label).onClick(() => this.press())
  }
}
