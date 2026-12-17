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
        Column({ space: 8 }) {
          Text('今天，也留下一点什么')
            .width('100%')
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('一个瞬间、一道想做的菜，都是家里的日常。')
            .width('100%')
            .fontSize(16)
            .lineHeight(24)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: 14 }) {
          Row() {
            Column({ space: 6 }) {
              Text('随手记')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary_dark'))
              Text('拍下宝宝此刻，再写一句或说一句')
                .fontSize(15)
                .fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('＋')
              .fontSize(38)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary_dark'))
          }
          .width('100%')

          Button('拍下此刻')
            .width('100%')
            .height(54)
            .onClick(() => {
              this.quickCaptureVisible = true;
            })
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#F2E8D6')
        .borderRadius($r('app.float.card_radius'))

        Row({ space: 14 }) {
          Column({ space: 8 }) {
            Text('家庭食谱')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text('把抖音、小红书里想做的菜收进来')
              .fontSize(14)
              .lineHeight(21)
              .fontColor($r('app.color.text_secondary'))
            Button('看看食谱')
              .backgroundColor($r('app.color.primary'))
              .onClick(() => {
                this.currentTab = 'recipes';
              })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          Column({ space: 8 }) {
            Text('不用急着做')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text('先记下来源和自己的想法，想下厨时再翻出来。')
              .fontSize(14)
              .lineHeight(21)
              .fontColor($r('app.color.text_secondary'))
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding(18)
        .backgroundColor($r('app.color.surface'))
        .borderRadius($r('app.float.card_radius'))
      }
      .width('100%')
      .padding(20)
    }
    .layoutWeight(1)
  }

  @Builder
  private bottomBar() {
    Row() {
      Column({ space: 3 }) {
        Text('⌂')
          .fontSize(24)
          .fontColor(this.currentTab === 'home' ? $r('app.color.primary') : $r('app.color.text_secondary'))
        Text('首页')
          .fontSize(12)
          .fontColor(this.currentTab === 'home' ? $r('app.color.primary') : $r('app.color.text_secondary'))
      }
      .layoutWeight(1)
      .onClick(() => {
        this.currentTab = 'home';
      })
      Column({ space: 3 }) {
        Text('▤')
          .fontSize(24)
          .fontColor(this.currentTab === 'recipes' ? $r('app.color.primary') : $r('app.color.text_secondary'))
        Text('食谱')
          .fontSize(12)
          .fontColor(this.currentTab === 'recipes' ? $r('app.color.primary') : $r('app.color.text_secondary'))
      }
      .layoutWeight(1)
      .onClick(() => {
        this.currentTab = 'recipes';
      })
      Column({ space: 3 }) {
        Text('○')
          .fontSize(24)
          .fontColor(this.currentTab === 'mine' ? $r('app.color.primary') : $r('app.color.text_secondary'))
        Text('我的')
          .fontSize(12)
          .fontColor(this.currentTab === 'mine' ? $r('app.color.primary') : $r('app.color.text_secondary'))
      }
      .layoutWeight(1)
      .onClick(() => {
        this.currentTab = 'mine';
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor($r('app.color.surface'))
    .border({ width: { top: 1 }, color: '#E8E4DC' })
  }

  @Builder
  private mineContent() {
    Column({ space: 18 }) {
      Text('我的')
        .width('100%')
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      Text('当前使用原生鸿蒙客户端。退出后本机不再保留访问令牌。')
        .width('100%')
        .fontSize(15)
        .lineHeight(23)
        .fontColor($r('app.color.text_secondary'))
      Button('退出登录')
        .onClick(() => {
          SessionStore.clear();
          this.loggedIn = false;
          this.currentTab = 'home';
        })
    }
    .width('100%')
    .layoutWeight(1)
    .padding(20)
    .alignItems(HorizontalAlign.Start)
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
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.page_background'))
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
