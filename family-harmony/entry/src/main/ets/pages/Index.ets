import { LoginPanel } from '../components/LoginPanel';
import { QuickCapturePanel } from '../components/QuickCapturePanel';
import { RecipePanel } from '../components/RecipePanel';
import { SessionStore } from '../service/SessionStore';

@Entry
@Component
struct Index {
  @StorageLink('quickAction') @Watch('onQuickActionChanged') quickAction: string = '';
  @State private loggedIn: boolean = false;
  @State private currentTab: string = 'home';
  @State private quickCaptureVisible: boolean = false;

  aboutToAppear(): void {
    this.loggedIn = SessionStore.getAccessToken().length > 0;
    if (this.quickAction === 'quick-capture') {
      this.quickCaptureVisible = true;
      this.quickAction = '';
    }
  }

  onQuickActionChanged(): void {
    if (this.quickAction === 'quick-capture') {
      this.currentTab = 'home';
      this.quickCaptureVisible = true;
      this.quickAction = '';
    }
  }

  @Builder
  private homeContent() {
    Scroll() {
      Column({ space: 18 }) {
        Row({ space: 12 }) {
          Image($r('app.media.brand_symbol')).width(44).height(44)
          Text('我们')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#172033')
          Blank()
          Column({ space: 1 }) {
            Text(this.currentTab === 'home' ? '家庭共享内容空间' : '')
              .fontSize(12)
              .fontColor('#2563EB')
          }
        }
        .width('100%')
        .padding({ top: 8, bottom: 2 })

        Column({ space: 14 }) {
          Row({ space: 8 }) {
            Row().width(24).height(2).backgroundColor('#2563EB')
            Text('一起发现，一起收藏，一起成长').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#2563EB')
          }
          Text('把值得的，\n都放进我们。')
            .width('100%')
            .fontSize(31)
            .lineHeight(42)
            .fontWeight(FontWeight.Bold)
            .fontColor('#0B1220')
          Text('育儿教育、餐桌灵感、值得看的视频和宝宝的可爱瞬间，一家人共同收藏、整理、分享。')
            .width('100%')
            .fontSize(15)
            .lineHeight(24)
            .fontColor('#667085')
          Row({ space: 10 }) {
            Button('拍下此刻  →')
              .layoutWeight(1)
              .height(50)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .backgroundColor('#0B1220')
              .borderRadius(14)
              .onClick(() => {
                this.quickCaptureVisible = true;
              })
            Button('看看食谱')
              .height(50)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#172033')
              .backgroundColor(Color.White)
              .border({ width: 1, color: '#D0D5DD' })
              .borderRadius(14)
              .onClick(() => {
                this.currentTab = 'recipes';
              })
          }.width('100%')
          Text('瞬间 · 餐桌 · 育儿教育 · 视频灵感')
            .width('100%')
            .fontSize(12)
            .fontColor('#98A2B3')
        }
        .width('100%')
        .padding(22)
        .alignItems(HorizontalAlign.Start)
        .backgroundColor(Color.White)
        .border({ width: 1, color: '#E4E7EC' })
        .borderRadius(24)

        Column({ space: 12 }) {
          Row() {
            Text('我们的共同内容库').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#2563EB')
            Blank()
            Text('持续丰富').fontSize(13).fontColor('#667085')
          }.width('100%')
          Text('不只是记录，更是一家人共同筛选和积累的内容。').fontSize(21).lineHeight(29).fontWeight(FontWeight.Bold).fontColor('#0B1220')
          Row({ space: 8 }) {
            Text('瞬间').fontSize(12).fontColor('#2563EB')
              .padding({ left: 10, right: 10, top: 5, bottom: 5 }).backgroundColor(Color.White).borderRadius(12)
            Text('食谱').fontSize(12).fontColor('#2563EB')
              .padding({ left: 10, right: 10, top: 5, bottom: 5 }).backgroundColor(Color.White).borderRadius(12)
            Text('育儿教育').fontSize(12).fontColor('#667085')
              .padding({ left: 10, right: 10, top: 5, bottom: 5 }).backgroundColor(Color.White).borderRadius(12)
            Text('视频灵感').fontSize(12).fontColor('#667085')
              .padding({ left: 10, right: 10, top: 5, bottom: 5 }).backgroundColor(Color.White).borderRadius(12)
          }.width('100%')
        }
        .width('100%')
        .padding(18)
        .alignItems(HorizontalAlign.Start)
        .backgroundColor('#EAF6F8')
        .borderRadius(22)
        .onClick(() => {
          this.quickCaptureVisible = true;
        })

        Row() {
          Text('今天想往“我们”里放点什么？').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#0B1220')
          Blank()
          Text('家庭空间  ↗').fontSize(14).fontColor('#667085')
        }.width('100%').margin({ top: 6 })

        Row({ space: 14 }) {
          Column({ space: 12 }) {
            Image($r('app.media.icon_camera')).width(40).height(40)
            Text('宝宝瞬间').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#0B1220')
            Text('照片、文字和语音\n都放进家庭相册').fontSize(14).lineHeight(21).fontColor('#667085')
          }
          .layoutWeight(1)
          .height(178)
          .padding(18)
          .alignItems(HorizontalAlign.Start)
          .backgroundColor('#EEF4FF')
          .borderRadius(20)
          .onClick(() => {
            this.quickCaptureVisible = true;
          })

          Column({ space: 12 }) {
            Image($r('app.media.icon_book')).width(40).height(40)
            Text('餐桌灵感').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#0B1220')
            Text('把想做的菜和\n来源一起收进来').fontSize(14).lineHeight(21).fontColor('#667085')
          }
          .layoutWeight(1)
          .height(178)
          .padding(18)
          .alignItems(HorizontalAlign.Start)
          .backgroundColor('#FFF5D9')
          .borderRadius(20)
          .onClick(() => {
            this.currentTab = 'recipes';
          })
        }.width('100%')
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 26 })
    }
    .layoutWeight(1)
    .backgroundColor(Color.White)
  }

  @Builder
  private navItem(label: string, value: string, icon: Resource) {
    Column({ space: 4 }) {
      Image(icon).width(25).height(25)
      Text(label)
        .fontSize(12)
        .fontWeight(this.currentTab === value ? FontWeight.Bold : FontWeight.Regular)
        .fontColor(this.currentTab === value ? '#2563EB' : '#667085')
    }
    .layoutWeight(1)
    .height(62)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentTab = value;
    })
  }

  @Builder
  private bottomBar() {
    Row() {
      this.navItem('首页', 'home', $r('app.media.icon_home'))
      this.navItem('食谱', 'recipes', $r('app.media.icon_book'))
      this.navItem('我的', 'mine', $r('app.media.icon_user'))
    }
    .width('100%')
    .height(64)
    .backgroundColor(Color.White)
    .border({ width: { top: 1 }, color: '#EEF0F3' })
  }

  @Builder
  private settingRow(title: string, subtitle: string, arrow: string) {
    Row({ space: 12 }) {
      Column({ space: 3 }) {
        Text(title).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#172033')
        Text(subtitle).fontSize(13).fontColor('#98A2B3')
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Text(arrow).fontSize(22).fontColor('#98A2B3')
    }
    .width('100%')
    .height(62)
  }

  @Builder
  private mineContent() {
    Scroll() {
      Column({ space: 18 }) {
        Text('我的').width('100%').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#172033').textAlign(TextAlign.Center)

        Column({ space: 14 }) {
          Row({ space: 14 }) {
            Text('檐').width(58).height(58).textAlign(TextAlign.Center)
              .fontSize(24).fontWeight(FontWeight.Bold).fontColor('#2563EB')
              .backgroundColor('#EFF4FF').borderRadius(29)
            Column({ space: 4 }) {
              Text('个人资料').fontSize(13).fontColor('#667085')
              Text('同檐用户').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#172033')
            }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            Text('已登录').fontSize(13).fontColor('#2563EB')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 }).backgroundColor('#EFF4FF').borderRadius(14)
          }.width('100%')
          Divider().color('#EEF0F3')
          Text('一家人共同收藏、整理和分享值得留下的内容。').width('100%').fontSize(15).lineHeight(23).fontColor('#667085')
        }
        .width('100%').padding(20).backgroundColor(Color.White)
        .border({ width: 1, color: '#E4E7EC' }).borderRadius(22)

        Text('我的家庭').width('100%').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#0B1220')
        Column() {
          this.settingRow('餐桌灵感', '家庭成员共同维护的私藏菜谱', '›')
          Divider().color('#EEF0F3')
          this.settingRow('家庭瞬间', '照片、文字与语音记录', '›')
          Divider().color('#EEF0F3')
          this.settingRow('账号与隐私', '手机号、密码和本机数据', '›')
        }
        .width('100%').padding({ left: 18, right: 18 }).backgroundColor(Color.White)
        .border({ width: 1, color: '#E4E7EC' }).borderRadius(20)

        Button('退出登录')
          .width('100%').height(48).fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor('#BB2E2E').backgroundColor(Color.White)
          .border({ width: 1, color: '#F3D8D8' }).borderRadius(12)
          .onClick(() => {
            SessionStore.clear();
            this.loggedIn = false;
            this.currentTab = 'home';
          })

        Text('隐私政策').width('100%').fontSize(15).fontColor('#2563EB').textAlign(TextAlign.Center).padding(12)
      }
      .width('100%').padding({ left: 20, right: 20, top: 10, bottom: 24 })
    }
    .layoutWeight(1).backgroundColor(Color.White)
  }

  build() {
    if (this.loggedIn) {
      if (this.quickCaptureVisible) {
        QuickCapturePanel({
          onClose: () => {
            this.quickCaptureVisible = false;
            this.currentTab = 'home';
          }
        })
      } else {
        Column() {
          if (this.currentTab === 'home') {
            this.homeContent()
          } else if (this.currentTab === 'recipes') {
            RecipePanel()
          } else {
            this.mineContent()
          }
          this.bottomBar()
        }
        .width('100%').height('100%').backgroundColor(Color.White)
      }
    } else {
      LoginPanel({
        onLoggedIn: () => {
          this.loggedIn = true;
        }
      })
    }
  }
}
