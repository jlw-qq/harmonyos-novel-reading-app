import { Announcement } from '../model/Announcement'
import apiService from '../common/ApiService'

@Entry
@Component
struct AnnouncementPage {
  @State announcements: Array<Announcement> = []
  @State isLoading: boolean = true
  private router = this.getUIContext().getRouter()

  aboutToAppear() {
    apiService.getAnnouncementList().then((data: Array<Announcement>) => {
      this.announcements = data
      this.isLoading = false
    }).catch(() => {
      this.isLoading = false
    })
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.blue_icon')).width(24).height(24).margin({ left: 12 })
          .onClick(() => { this.router.back() })
        Text('系统公告').fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Blank().width(48)
      }.width('100%').height(56).backgroundColor('#F5F5F5')

      if (this.isLoading) {
        LoadingProgress().width(32).height(32).margin({ top: 60 })
      } else if (this.announcements.length === 0) {
        Text('暂无公告').fontSize(16).fontColor(Color.Gray).margin({ top: 60 })
      } else {
        List({ space: 12 }) {
          ForEach(this.announcements, (item: Announcement) => {
            ListItem() {
              Column({ space: 8 }) {
                Row({ space: 8 }) {
                  if (item.isTop === 1) {
                    Text('置顶').fontSize(11).fontColor(Color.White)
                      .backgroundColor(Color.Red).borderRadius(4)
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  }
                  Text(item.title).fontSize(16).fontWeight(FontWeight.Bold)
                }
                Text(item.content).fontSize(14).fontColor(Color.Gray).lineHeight(20)
                  .maxLines(3).textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(item.createTime).fontSize(12).fontColor('#999999')
              }.width('100%').padding(16).borderRadius(8).backgroundColor(Color.White)
            }
          })
        }.width('100%').height('100%').padding(12)
      }
    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }
}
