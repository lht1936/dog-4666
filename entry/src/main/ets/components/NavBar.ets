@Component
export struct NavBar {
  title: string = '';
  showBack: boolean = false;
  showRight: boolean = false;
  rightTitle: string = '';
  onBackClick?: () => void;
  onRightClick?: () => void;

  build() {
    Row() {
      if (this.showBack) {
        Button() {
          Text('←')
            .fontSize(24)
            .fontColor('#333333')
        }
        .type(ButtonType.Normal)
        .width(44)
        .height(44)
        .backgroundColor(Color.Transparent)
        .margin({ left: 8 })
        .onClick(() => {
          if (this.onBackClick) {
            this.onBackClick();
          }
        })
      }

      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: this.showBack ? -44 : 0, right: this.showRight ? -44 : 0 })

      if (this.showRight) {
        Button() {
          Text(this.rightTitle)
            .fontSize(16)
            .fontColor('#007AFF')
        }
        .type(ButtonType.Normal)
        .width(60)
        .height(44)
        .backgroundColor(Color.Transparent)
        .margin({ right: 8 })
        .onClick(() => {
          if (this.onRightClick) {
            this.onRightClick();
          }
        })
      }
    }
    .width('100%')
    .height(56)
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: { bottom: '#EEEEEE' } })
  }
}
