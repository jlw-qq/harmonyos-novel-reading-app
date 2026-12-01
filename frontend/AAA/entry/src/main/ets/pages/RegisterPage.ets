import { Context } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'
import apiService, { setToken } from '../common/ApiService'
import preferencesUtil from '../common/PreferencesUtil'

@Entry
@Component
struct RegisterPage {
  @State username: string = ''
  @State password: string = ''
  @State nickname: string = ''
  private router = this.getUIContext().getRouter()
  private context = this.getUIContext().getHostContext() as Context

  register() {
    if (!this.username.trim() || !this.password.trim()) {
      promptAction.showToast({ message: '请输入用户名和密码' })
      return
    }
    let nick = this.nickname.trim() || this.username.trim()

    apiService.register(this.username, this.password, nick).then((success: boolean) => {
      if (!success) {
        throw new Error('注册失败')
      }
      return apiService.login(this.username, this.password)
    }).then((token: string) => {
      setToken(token)
      return preferencesUtil.saveToken(this.context, token).then(() => {
        return apiService.getUserInfo()
      })
    }).then((userInfo: object) => {
      let user = userInfo as Record<string, Object>
      let userId = user['id'] as number
      return preferencesUtil.saveUserId(this.context, userId).then(() => {
        return preferencesUtil.saveUserInfo(this.context, userInfo)
      })
    }).then(() => {
      AppStorage.set<string>('myNickname', '')
      AppStorage.set<string>('myAvatar', '')
      promptAction.showToast({ message: '注册成功，已自动登录' })
      this.router.clear()
      this.router.pushUrl({ url: 'pages/Index' })
    }).catch((err: string) => {
      promptAction.showToast({ message: err || '操作失败' })
    })
  }

  build() {
    Column({ space: 16 }) {
      Text('注册').fontSize(28).fontWeight(FontWeight.Bold).margin({ top: 60, bottom: 40 })

      TextInput({ placeholder: '请输入用户名', text: this.username })
        .height(48).onChange((v: string) => { this.username = v })

      TextInput({ placeholder: '请输入昵称', text: this.nickname })
        .height(48).onChange((v: string) => { this.nickname = v })

      TextInput({ placeholder: '请输入密码', text: this.password })
        .height(48).type(InputType.Password)
        .onChange((v: string) => { this.password = v })

      Button('注册').width('100%').height(48).backgroundColor(Color.Blue)
        .onClick(() => { this.register() })

      Text('已有账号？去登录').fontSize(14).fontColor(Color.Blue)
        .onClick(() => { this.router.back() })
    }
    .width('100%').height('100%').padding({ left: 32, right: 32 })
  }
}
