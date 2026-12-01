import { Context } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'
import apiService from '../common/ApiService'
import { setAdminInfo } from '../common/AdminState'
import preferencesUtil from '../common/PreferencesUtil'

@Entry
@Component
struct AdminLoginPage {
  @State username: string = ''
  @State password: string = ''
  private router = this.getUIContext().getRouter()
  private context = this.getUIContext().getHostContext() as Context

  login() {
    if (!this.username.trim()) {
      promptAction.showToast({ message: '请输入管理员用户名' })
      return
    }
    if (!this.password.trim()) {
      promptAction.showToast({ message: '请输入密码' })
      return
    }

    apiService.adminLogin(this.username, this.password).then((data: Record<string, Object>) => {
      let user = data['user'] as Object
      setAdminInfo(user)
      preferencesUtil.saveAdminInfo(this.context, user).then(() => {
        promptAction.showToast({ message: '管理员登录成功' })
        AppStorage.set<number>('bookshelfRefresh', Date.now())
        this.router.clear()
        this.router.pushUrl({ url: 'pages/Index' })
      })
    }).catch((err: Error) => {
      promptAction.showToast({ message: err.message })
    })
  }

  build() {
    Column({ space: 16 }) {
      Text('管理员登录').fontSize(28).fontWeight(FontWeight.Bold).margin({ top: 60, bottom: 40 })

      TextInput({ placeholder: '管理员用户名', text: this.username })
        .height(48).onChange((v: string) => { this.username = v })

      TextInput({ placeholder: '密码', text: this.password })
        .height(48).type(InputType.Password)
        .onChange((v: string) => { this.password = v })

      Button('登录').width('100%').height(48).backgroundColor(Color.Blue)
        .onClick(() => { this.login() })
    }
    .width('100%').height('100%').padding({ left: 32, right: 32 })
  }
}
