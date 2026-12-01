import { promptAction } from '@kit.ArkUI'

@Entry
@Component
struct AdminPage {
  private router = this.getUIContext().getRouter()

  build() {
    Column({ space: 16 }) {
      Text('管理后台').fontSize(24).fontWeight(FontWeight.Bold).margin({ top: 20 })

      Button('书籍管理').width('80%').height(50).backgroundColor(Color.Blue)
        .onClick(() => { this.router.pushUrl({ url: 'pages/AdminBookPage' }) })

      Button('用户管理').width('80%').height(50).backgroundColor(Color.Green)
        .onClick(() => { this.router.pushUrl({ url: 'pages/AdminUserPage' }) })

      Button('分类管理').width('80%').height(50).backgroundColor(Color.Orange)
        .onClick(() => { this.router.pushUrl({ url: 'pages/AdminCategoryPage' }) })

      Button('公告管理').width('80%').height(50).backgroundColor('#9C27B0')
        .onClick(() => { this.router.pushUrl({ url: 'pages/AdminAnnouncementPage' }) })

      Blank()
      Button('返回').width('80%').height(44).backgroundColor(Color.Gray)
        .onClick(() => { this.router.back() })
    }
    .width('100%').height('100%').padding(32).alignItems(HorizontalAlign.Center)
  }
}
