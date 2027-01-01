import { AppIcon } from '../components/AppIcon';
import { CoopMotion } from '../design/CoopMotion';

const POSTER_ASPECT_RATIO: number = 720 / 448;
const START_BUTTON_HEIGHT: number = 48;

/** SVG scenery and button surfaces, with readable native text and a real button. */
@Component
export struct HubHeroBanner {
  @Prop isDarkMode: boolean = false;
  @Prop gameTitle: string = '鸡窝水果摊';
  @Prop spacious: boolean = false;
  @Prop compact: boolean = false;
  @Prop bannerHeight: number = 218;
  @Prop availableWidth: number = 390;
  @Prop textScale: number = 1;
  startGame: () => void = () => {};
  @State private buttonPressed: boolean = false;

  build() {
    if (this.textScale > 1.25 || this.availableWidth < 268) {
      Column({ space: 12 }) {
        this.Illustration(126, 134)
        Text('没网也能玩一窝').fontSize(22).fontWeight(FontWeight.Bold)
          .fontColor(this.isDarkMode ? '#FFF0D2' : '#634226').textAlign(TextAlign.Center)
        Text(this.gameTitle).fontSize(12).fontColor(this.secondaryColor()).textAlign(TextAlign.Center)
        this.StartButton()
      }.width('100%').padding(20).borderRadius(24)
      .backgroundColor(this.isDarkMode ? '#302C27' : '#FFF0D5')
      .border({ width: 1, color: this.isDarkMode ? '#584A36' : '#DFC197' })
    } else if (this.spacious || (this.compact && this.availableWidth >= 390)) {
      Stack({ alignContent: Alignment.End }) {
        if (this.availableWidth >= (this.compact ? 520 : 600)) {
          Image($rawfile(this.isDarkMode ? 'app/home/home_corner_dark.svg' : 'app/home/home_corner_light.svg'))
            .width(Math.min(this.availableWidth * .3, this.bannerHeight * 1.1)).height('100%')
            .objectFit(ImageFit.Fill).draggable(false).hitTestBehavior(HitTestMode.None).accessibilityLevel('no')
        }
        Row({ space: this.compact ? 16 : 20 }) {
          this.Illustration(this.availableWidth * (this.compact ? .29 : .32), this.bannerHeight - (this.compact ? 12 : 20))
          Column({ space: this.compact ? 5 : 10 }) {
            Text('随时来一局').fontSize(11).fontColor(this.secondaryColor()).letterSpacing(2)
            Text('没网也能玩一窝')
              .fontSize(this.compact ? 21 : 28).fontWeight(FontWeight.Bold)
              .maxLines(1).minFontSize(19).maxFontSize(this.compact ? 21 : 28)
              .fontColor(this.isDarkMode ? '#FFF0D2' : '#634226')
            Text(this.gameTitle).fontSize(12).fontColor(this.secondaryColor())
              .maxLines(this.compact ? 1 : 2).textOverflow({ overflow: TextOverflow.Ellipsis })
            this.StartButton()
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        }
        .width('100%').height('100%').padding({ left: 20, right: this.availableWidth >= 600 ? '18%' : 20 })
      }
      .width('100%').height(this.bannerHeight)
      .borderRadius(24).clip(true)
      .backgroundColor(this.isDarkMode ? '#302C27' : '#FFF0D5')
      .border({ width: 1, color: this.isDarkMode ? '#584A36' : '#DFC197' })
    } else {
      Stack({ alignContent: Alignment.End }) {
        Image($rawfile(this.isDarkMode ? 'app/home/home_poster_dark.svg' : 'app/home/home_poster_light.svg'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Contain)
          .draggable(false)
          .hitTestBehavior(HitTestMode.None)
          .accessibilityLevel('no')
        Column({ space: this.availableWidth < 320 ? 4 : 7 }) {
          Text('随时来一局')
            .fontSize(10)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.secondaryColor())
            .letterSpacing(1)
            .height(14)
          Text('鸡窝游戏')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isDarkMode ? '#FFF0D2' : '#634226')
            .height(34)
            .maxLines(1)
            .minFontSize(21)
            .maxFontSize(26)
          Text('没网也能玩一窝')
            .fontSize(11)
            .fontColor(this.secondaryColor())
            .constraintSize({ minHeight: 18 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          this.StartButton()
        }
        .width('50%')
        .padding({ right: 18, top: this.availableWidth < 320 ? 12 : 6 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .aspectRatio(POSTER_ASPECT_RATIO)
      .borderRadius(24)
      .clip(true)
      .backgroundColor(this.isDarkMode ? '#302C27' : '#FFF0D5')
      .border({ width: 1, color: this.isDarkMode ? '#584A36' : '#DFC197' })
    }
  }

  @Builder
  Illustration(artWidth: number, artHeight: number) {
    Image($rawfile(this.isDarkMode ? 'app/home/home_illustration_dark.svg' : 'app/home/home_illustration_light.svg'))
      .width(artWidth).height(artHeight).objectFit(ImageFit.Contain)
      .draggable(false).hitTestBehavior(HitTestMode.None).accessibilityLevel('no')
  }

  @Builder
  StartButton() {
    Button({ type: ButtonType.Normal, stateEffect: false }) {
      Stack({ alignContent: Alignment.Center }) {
        Image($rawfile(this.isDarkMode
          ? 'app/home/home_start_button_dark.svg' : 'app/home/home_start_button_light.svg'))
          .width('100%')
          .height(START_BUTTON_HEIGHT)
          .objectFit(ImageFit.Fill)
          .draggable(false)
          .hitTestBehavior(HitTestMode.None)
          .accessibilityLevel('no')
        Row({ space: 8 }) {
          Text('开始游戏')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor('#55351E')
          AppIcon({ name: 'play', iconSize: 15, tint: '#55351E' })
        }
        .margin({ bottom: 4 })
        .hitTestBehavior(HitTestMode.None)
      }
      .width('100%')
      .height(START_BUTTON_HEIGHT)
    }
    .width('100%')
    .constraintSize({ maxWidth: 152 })
    .height(START_BUTTON_HEIGHT)
    .padding(0)
    .borderRadius(0)
    .backgroundColor(Color.Transparent)
    .scale({ x: this.buttonPressed ? 0.97 : 1, y: this.buttonPressed ? 0.97 : 1 })
    .translate({ y: this.buttonPressed ? 1 : 0 })
    .accessibilityGroup(true)
    .accessibilityText(`开始游戏，${this.gameTitle}`)
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.setButtonPressed(true);
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.setButtonPressed(false);
      }
    })
    .onClick(() => this.startGame())
  }

  private setButtonPressed(pressed: boolean): void {
    this.getUIContext().animateTo({ duration: CoopMotion.pressDuration, curve: Curve.EaseOut }, () => {
      this.buttonPressed = pressed;
    });
  }

  private secondaryColor(): string {
    return this.isDarkMode ? '#D1B991' : '#906C46';
  }
}
