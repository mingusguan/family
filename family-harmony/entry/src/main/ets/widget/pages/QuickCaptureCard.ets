@Entry
@Component
struct QuickCaptureCard {
  build() {
    FormLink({
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        action: 'quick-capture'
      }
    }) {
      Column({ space: 10 }) {
        Text('＋')
          .fontSize(42)
          .fontWeight(FontWeight.Bold)
          .fontColor('#34543A')
        Text('拍下此刻')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#253128')
        Text('照片 · 文字 · 语音')
          .fontSize(14)
          .fontColor('#667168')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F5EFE4')
    }
  }
}
