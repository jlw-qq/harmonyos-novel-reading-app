import { promptAction } from '@kit.ArkUI'
import apiService from '../common/ApiService'
import { Announcement } from '../model/Announcement'

@Entry
@Component
struct AdminAnnouncementPage {
  @State list: Array<Announcement> = []
  @State filtered: Array<Announcement> = []
  @State keyword: string = ''
  @State showForm: boolean = false
  @State editId: number = 0
  @State formTitle: string = ''
  @State formContent: string = ''
  @State formIsTop: number = 0
  @State formStatus: number = 1
  private router = this.getUIContext().getRouter()

  aboutToAppear() {
    this.loadList()
  }

  loadList() {
    apiService.adminGetAnnouncements().then((data: Array<Announcement>) => {
      this.list = data
      this.doFilter()
    }).catch(() => {
      promptAction.showToast({ message: '加载失败' })
    })
  }

  doFilter() {
    if (this.keyword.trim() === '') {
      this.filtered = this.list
    } else {
      let kw = this.keyword.toLowerCase()
      this.filtered = this.list.filter((a: Announcement) => {
        return a.title.toLowerCase().includes(kw)
      })
    }
  }

  onSearch(v: string) {
    this.keyword = v
    this.doFilter()
  }

  openAddForm() {
    this.editId = 0
    this.formTitle = ''
    this.formContent = ''
    this.formIsTop = 0
    this.formStatus = 1
    this.showForm = true
  }

  openEditForm(a: Announcement) {
    this.editId = a.id
    this.formTitle = a.title
    this.formContent = a.content
    this.formIsTop = a.isTop
    this.formStatus = a.status
    this.showForm = true
  }

  save() {
    let obj: Record<string, Object> = {}
    if (this.editId > 0) {
      obj['id'] = this.editId
    }
    obj['title'] = this.formTitle
    obj['content'] = this.formContent
    obj['isTop'] = this.formIsTop
    obj['status'] = this.formStatus

    if (this.editId > 0) {
      apiService.adminUpdateAnnouncement(obj).then((ok: boolean) => {
        if (ok) {
          promptAction.showToast({ message: '更新成功' })
          this.showForm = false
          this.loadList()
        } else {
          promptAction.showToast({ message: '更新失败' })
        }
      })
    } else {
      apiService.adminAddAnnouncement(obj).then((ok: boolean) => {
        if (ok) {
          promptAction.showToast({ message: '新增成功' })
          this.showForm = false
          this.loadList()
        } else {
          promptAction.showToast({ message: '新增失败' })
        }
      })
    }
  }

  deleteItem(id: number) {
    promptAction.showDialog({
      title: '提示',
      message: '确定删除该公告吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#E53935' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        apiService.adminDeleteAnnouncement(id).then((ok: boolean) => {
          if (ok) {
            promptAction.showToast({ message: '删除成功' })
            this.loadList()
          } else {
            promptAction.showToast({ message: '删除失败' })
          }
        })
      }
    })
  }

  build() {
    Column() {
      if (this.showForm) {
        Column({ space: 8 }) {
          Text(this.editId > 0 ? '编辑公告' : '新增公告').fontSize(20).fontWeight(FontWeight.Bold).margin({ bottom: 8 })

          TextInput({ placeholder: '公告标题', text: this.formTitle }).height(40).onChange((v) => { this.formTitle = v })

          TextInput({ placeholder: '公告内容', text: this.formContent }).height(80).onChange((v) => { this.formContent = v })

          Row({ space: 10 }) {
            Text('置顶：')
            Button(this.formIsTop == 1 ? '已置顶' : '不置顶').height(36).fontSize(14)
              .backgroundColor(this.formIsTop == 1 ? Color.Orange : Color.Gray)
              .onClick(() => { this.formIsTop = this.formIsTop == 1 ? 0 : 1 })
          }

          Row({ space: 10 }) {
            Text('状态：')
            Button(this.formStatus == 1 ? '已发布' : '草稿').height(36).fontSize(14)
              .backgroundColor(this.formStatus == 1 ? Color.Green : Color.Gray)
              .onClick(() => { this.formStatus = this.formStatus == 1 ? 0 : 1 })
          }

          Row({ space: 10 }) {
            Button('保存').backgroundColor(Color.Blue).onClick(() => { this.save() })
            Button('取消').backgroundColor(Color.Gray).onClick(() => { this.showForm = false })
          }.margin({ top: 8 })
        }.width('100%').padding(16)
      } else {
        Row({ space: 8 }) {
          Text('公告管理').fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1)
          Button('新增').backgroundColor(Color.Blue).onClick(() => { this.openAddForm() })
        }.width('100%').padding(16)

        TextInput({ placeholder: '搜索公告标题', text: this.keyword })
          .height(36).margin({ left: 16, right: 16 })
          .onChange((v) => { this.onSearch(v) })

        Scroll() {
          Column({ space: 6 }) {
            ForEach(this.filtered, (a: Announcement) => {
              Column({ space: 4 }) {
                Text(a.title).fontSize(16).fontWeight(FontWeight.Bold).width('100%')

                Row({ space: 10 }) {
                  if (a.isTop == 1) {
                    Text('⭐ 置顶').fontSize(12).fontColor(Color.Orange)
                  }
                  Text(a.status == 1 ? '已发布' : '草稿').fontSize(12)
                    .fontColor(a.status == 1 ? Color.Green : Color.Gray)
                  Text('ID: ' + a.id.toString()).fontSize(12).fontColor(Color.Gray)
                }.width('100%')

                Text(a.createTime).fontSize(12).fontColor(Color.Gray).width('100%')

                Row({ space: 10 }) {
                  Button('编辑').height(32).fontSize(13).backgroundColor(Color.Blue)
                    .onClick(() => { this.openEditForm(a) })
                  Button('删除').height(32).fontSize(13).backgroundColor(Color.Red)
                    .onClick(() => { this.deleteItem(a.id) })
                }.width('100%').justifyContent(FlexAlign.End)
              }.width('100%').padding(12).border({ width: 1, color: '#EEEEEE' }).borderRadius(6)
            })
          }.width('100%').padding({ left: 16, right: 16 })
        }.layoutWeight(1)
      }
    }.width('100%').height('100%').alignItems(HorizontalAlign.Center)
  }
}
