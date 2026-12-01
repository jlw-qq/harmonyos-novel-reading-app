import { Context } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'
import apiService from '../common/ApiService'
import preferencesUtil from '../common/PreferencesUtil'
import { getAdminInfo, setAdminInfo } from '../common/AdminState'

@Entry
@Component
export struct My {
  @State adminUser: Object | null = null
  @State isLoggedIn: boolean = false
  @State username: string = ''
  @State nickname: string = ''
  @State avatar: string = ''
  @StorageProp('myNickname') storageNickname: string = ''
  @StorageProp('myAvatar') storageAvatar: string = ''
  private router = this.getUIContext().getRouter()
  private context = this.getUIContext().getHostContext() as Context

  aboutToAppear() {
    this.adminUser = getAdminInfo()
    if (this.adminUser == null) {
      this.loadAdminInfo()
    }
    this.loadUserInfo()
  }

  async loadUserInfo() {
    let token = await preferencesUtil.getToken(this.context)
    if (token) {
      let userInfo = await preferencesUtil.getUserInfo(this.context)
      if (userInfo) {
        let info = userInfo as Record<string, string>
        this.username = info['username'] || ''
        this.nickname = info['nickname'] || ''
        this.avatar = info['avatar'] || ''
        this.isLoggedIn = true
        return
      }
    }
    this.isLoggedIn = false
  }

  async loadAdminInfo() {
    let info = await preferencesUtil.getAdminInfo(this.context)
    if (info) {
      this.adminUser = info
      setAdminInfo(info)
    }
  }

  adminDisplayText(key: string): string {
    let info = this.adminUser as Record<string, Object> || {}
    return String(info[key] ?? '')
  }

  displayAvatar(): string {
    return this.storageAvatar || this.avatar
  }

  logout() {
    promptAction.showDialog({
      title: '提示',
      message: '确定退出登录吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#E53935' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        AppStorage.set<string>('myNickname', '')
        AppStorage.set<string>('myAvatar', '')
        preferencesUtil.clearAll(this.context).then(() => {
          this.isLoggedIn = false
          AppStorage.set<number>('bookshelfRefresh', Date.now())
        })
      }
    })
  }

  adminLogout() {
    setAdminInfo(null)
    this.adminUser = null
    preferencesUtil.removeAdminInfo(this.context).then(() => {
      promptAction.showToast({ message: '已退出管理' })
      this.router.replaceUrl({ url: 'pages/Index' })
    })
  }

  build() {
    Column() {
      if (this.adminUser != null) {
        Column() {
          Column({ space: 12 }) {
            Image($r('app.media.blue_face')).width(72).height(72).margin({ top: 40 })
            Text('管理员：' + (this.adminDisplayText('realName') || this.adminDisplayText('username') || '管理员'))
              .fontSize(20).fontWeight(FontWeight.Bold)
            Text('角色：' + (this.adminDisplayText('role') || '管理员'))
              .fontSize(14).fontColor(Color.Gray)
          }.width('100%')
          Divider().margin({ top: 20, bottom: 20 })
          Row() {
            Text('管理后台').fontSize(16)
            Blank()
            Image($r('app.media.gray_icon')).width(20).height(20)
          }.width('100%').height(48).padding({ left: 20, right: 20 }).borderRadius(8)
          .onClick(() => {
            this.router.pushUrl({ url: 'pages/AdminPage' })
          })
          Button('退出管理').width('90%').height(44).backgroundColor(Color.Orange).margin({ top: 40 })
            .onClick(() => { this.adminLogout() })
        }.width('100%').height('100%').alignItems(HorizontalAlign.Center)
      } else if (!this.isLoggedIn) {
        Column({ space: 20 }) {
          Image($r('app.media.blue_face')).width(80).height(80).margin({ top: 60 })
          Text('未登录').fontSize(18).fontColor(Color.Gray)
          Button('点击登录').width(200).height(44).backgroundColor(Color.Blue)
            .onClick(() => { this.router.pushUrl({ url: 'pages/LoginPage' }) })
          Button('管理员登录').width(200).height(44).backgroundColor(Color.Gray)
            .onClick(() => { this.router.pushUrl({ url: 'pages/AdminLoginPage' }) })
        }.width('100%').height('100%')
      } else {
        Column() {
          Column({ space: 12 }) {
            Column() {
              if (this.displayAvatar().startsWith('http')) {
                Image(this.displayAvatar()).width(82).height(82).borderRadius(36).margin({ top: 40 }).objectFit(ImageFit.Cover)
              } else {
                Image($r('app.media.blue_face')).width(82).height(82).margin({ top: 40 })
              }
              Text(this.storageNickname || this.nickname || this.username).fontSize(20).fontWeight(FontWeight.Bold)
            }.onClick(() => {
              this.router.pushUrl({ url: 'pages/UserSettingsPage' })
            })
            Text('ID: ' + this.username).fontSize(14).fontColor(Color.Gray)
          }.width('100%')
          Divider().margin({ top: 20, bottom: 10 })
          Column({ space: 0 }) {
            Row() {
              Text('系统公告').fontSize(16)
              Blank()
              Image($r('app.media.gray_icon')).width(20).height(20)
            }.width('100%').height(48).padding({ left: 20, right: 20 }).borderRadius(8)
            .onClick(() => {
              this.router.pushUrl({ url: 'pages/AnnouncementPage' })
            })
            Row() {
              Text('个人设置').fontSize(16)
              Blank()
              Image($r('app.media.gray_icon')).width(20).height(20)
            }.width('100%').height(48).padding({ left: 20, right: 20 }).borderRadius(8)
            .onClick(() => {
              this.router.pushUrl({ url: 'pages/UserSettingsPage' })
            })
          }.width('100%')
          Button('退出登录').width('90%').height(44).backgroundColor(Color.Red).margin({ top: 40 })
            .onClick(() => { this.logout() })
        }.width('100%').height('100%').alignItems(HorizontalAlign.Center)
      }
    }.width('100%').height('100%').backgroundColor('#ffcdeeee')
  }
}
