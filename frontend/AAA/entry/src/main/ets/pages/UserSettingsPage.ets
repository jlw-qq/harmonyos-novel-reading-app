import { promptAction } from '@kit.ArkUI'
import { Context } from '@kit.AbilityKit'
import apiService from '../common/ApiService'
import preferencesUtil from '../common/PreferencesUtil'

@Entry
@Component
struct UserSettingsPage {
  @State nickname: string = ''
  @State avatarUrl: string = ''
  @State previewUrl: string = ''
  @State userId: number = 0
  private router = this.getUIContext().getRouter()
  private context = this.getUIContext().getHostContext() as Context

  aboutToAppear() {
    this.loadUserInfo()
  }

  async loadUserInfo() {
    let info = await preferencesUtil.getUserInfo(this.context)
    if (info) {
      let user = info as Record<string, Object>
      this.userId = user['id'] as number
      this.nickname = (user['nickname'] as string) || ''
      this.avatarUrl = (user['avatar'] as string) || ''
      this.previewUrl = this.avatarUrl
    }
  }

  save() {
    if (this.nickname.trim() === '') {
      promptAction.showToast({ message: '昵称不能为空' })
      return
    }
    let data: Record<string, Object> = {}
    data['id'] = this.userId
    data['nickname'] = this.nickname.trim()
    data['avatar'] = this.previewUrl

    apiService.updateUserInfo(data).then((ok: boolean) => {
      if (ok) {
        apiService.getUserInfo().then((newInfo: Object) => {
          preferencesUtil.saveUserInfo(this.context, newInfo).then(() => {
            AppStorage.set<string>('myNickname', this.nickname.trim())
            AppStorage.set<string>('myAvatar', this.previewUrl)
            promptAction.showToast({ message: '保存成功' })
            this.router.back()
          })
        })
      } else {
        promptAction.showToast({ message: '保存失败' })
      }
    }).catch(() => {
      promptAction.showToast({ message: '操作失败' })
    })
  }

  build() {
    Column({ space: 16 }) {
      Text('个人设置').fontSize(22).fontWeight(FontWeight.Bold).margin({ top: 20 })

      Column({ space: 8 }) {
        Text('当前头像').fontSize(14).fontColor(Color.Gray).width('100%')
        if (this.previewUrl.startsWith('http')) {
          Image(this.previewUrl).width(80).height(80).borderRadius(40)
            .objectFit(ImageFit.Cover)
        } else {
          Image($r('app.media.blue_face')).width(80).height(80).borderRadius(40)
        }
      }.width('100%').alignItems(HorizontalAlign.Center)

      TextInput({ placeholder: '头像图片URL', text: this.avatarUrl })
        .height(40).onChange((v) => { this.avatarUrl = v })

      Button('预览头像').height(36).fontSize(14).backgroundColor(Color.Gray)
        .onClick(() => { this.previewUrl = this.avatarUrl || '' })
        .margin({ top: -8 })

      Divider().margin({ top: 4, bottom: 4 })

      Text('昵称').fontSize(14).fontColor(Color.Gray).width('100%')
      TextInput({ placeholder: '请输入昵称', text: this.nickname })
        .height(40).onChange((v) => { this.nickname = v })

      Row({ space: 10 }) {
        Button('保存').width('45%').height(44).backgroundColor(Color.Blue)
          .onClick(() => { this.save() })
        Button('取消').width('45%').height(44).backgroundColor(Color.Gray)
          .onClick(() => { this.router.back() })
      }.margin({ top: 20 })
    }
    .width('100%').height('100%').padding(24).alignItems(HorizontalAlign.Center)
  }
}
