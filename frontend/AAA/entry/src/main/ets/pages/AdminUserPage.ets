import { promptAction } from '@kit.ArkUI'
import apiService from '../common/ApiService'

@Entry
@Component
struct AdminUserPage {
  @State users: Array<Object> = []
  @State pageNum: number = 1
  @State total: number = 0
  private router = this.getUIContext().getRouter()

  aboutToAppear() {
    this.loadUsers()
  }

  loadUsers() {
    let pageSize: number = 10
    apiService.adminGetUsers(this.pageNum, pageSize).then((data: Record<string, Object>) => {
      this.users = data['records'] as Array<Object>
      this.total = data['total'] as number
    }).catch(() => {
      promptAction.showToast({ message: '加载失败' })
    })
  }

  toggleStatus(user: Object) {
    let u = user as Record<string, Object>
    let id = u['id'] as number
    let currentStatus = u['status'] as number
    let newStatus = currentStatus == 1 ? 0 : 1
    let label = newStatus == 1 ? '启用' : '禁用'
    promptAction.showDialog({
      title: '提示',
      message: '确定' + label + '该用户吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#E53935' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        apiService.adminUpdateUserStatus(id, newStatus).then((ok: boolean) => {
          if (ok) {
            promptAction.showToast({ message: label + '成功' })
            this.loadUsers()
          } else {
            promptAction.showToast({ message: '操作失败' })
          }
        })
      }
    })
  }

  deleteUser(id: number) {
    promptAction.showDialog({
      title: '提示',
      message: '确定删除该用户吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#E53935' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        apiService.adminDeleteUser(id).then((ok: boolean) => {
          if (ok) {
            promptAction.showToast({ message: '删除成功' })
            this.loadUsers()
          } else {
            promptAction.showToast({ message: '删除失败' })
          }
        })
      }
    })
  }

  getU(user: Object, key: string): Object {
    return (user as Record<string, Object>)[key]
  }

  build() {
    Column() {
      Text('用户管理').fontSize(20).fontWeight(FontWeight.Bold).margin({ top: 16, bottom: 8 })

      Scroll() {
        Column({ space: 6 }) {
          ForEach(this.users, (user: Object) => {
            Column() {
              Text('ID: ' + (this.getU(user, 'id') as number).toString() + '  ' + (this.getU(user, 'username') as string))
                .fontSize(15).fontWeight(FontWeight.Bold).width('100%')
              Text('昵称: ' + ((this.getU(user, 'nickname') as string) || '-'))
                .fontSize(13).fontColor(Color.Gray).width('100%')
              Text('状态: ' + ((this.getU(user, 'status') as number) == 1 ? '正常' : '禁用'))
                .fontSize(13).fontColor(Color.Gray).width('100%')
              Row({ space: 10 }) {
                Button((this.getU(user, 'status') as number) == 1 ? '禁用' : '启用')
                  .height(32).fontSize(13)
                  .backgroundColor((this.getU(user, 'status') as number) == 1 ? Color.Orange : Color.Green)
                  .onClick(() => { this.toggleStatus(user) })
                Button('删除').height(32).fontSize(13).backgroundColor(Color.Red)
                  .onClick(() => { this.deleteUser(this.getU(user, 'id') as number) })
              }.width('100%').justifyContent(FlexAlign.End)
            }.width('100%').padding(12).border({ width: 1, color: '#EEEEEE' }).borderRadius(6)
          })
        }.width('100%').padding({ left: 16, right: 16 })
      }.layoutWeight(1)

      Row({ space: 10 }) {
        Button('上一页').onClick(() => {
          if (this.pageNum > 1) { this.pageNum--; this.loadUsers() }
        })
        Text('第 ' + this.pageNum.toString() + ' 页')
        Button('下一页').onClick(() => {
          if (this.pageNum * 10 < this.total) { this.pageNum++; this.loadUsers() }
        })
      }.padding(16)
    }.width('100%').height('100%')
  }
}
