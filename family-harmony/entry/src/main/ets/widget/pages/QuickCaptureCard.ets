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
        Image($r('app.media.icon_camera'))
          .width(38)
          .height(38)
        Text('拍下此刻')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#172033')
        Text('照片 · 文字 · 语音')
          .fontSize(14)
          .fontColor('#667085')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#EEF4FF')
    }
  }
}
