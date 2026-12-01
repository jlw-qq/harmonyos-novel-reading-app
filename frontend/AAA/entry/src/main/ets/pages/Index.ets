import {Book} from '../demo/Book'
import {ProductHome} from '../demo/ProductHome'
import {Ranking} from '../demo/Ranking'
import {My} from '../demo/My'
import { getAdminInfo, setAdminInfo } from '../common/AdminState'
import preferencesUtil from '../common/PreferencesUtil'
import { Context } from '@kit.AbilityKit'

@Entry
@Component
struct Index {
  @State current: number = 0
  @State adminInfo: Object | null = getAdminInfo()
  private context: Context = this.getUIContext().getHostContext() as Context

  aboutToAppear() {
    if (this.adminInfo == null) {
      this.loadAdminFromPrefs()
    }
  }

  async loadAdminFromPrefs() {
    let info = await preferencesUtil.getAdminInfo(this.context)
    if (info) {
      setAdminInfo(info)
      this.adminInfo = info
    }
  }

  @Builder tabBuilder(index: number,name: string,selectIcon: Resource,normalIcon: Resource) {
    Stack() {
      Image(this.current==index ? $r('app.media.tab_bg_selected') : $r('app.media.tab_bg_normal'))
        .width('100%').height('100%').objectFit(ImageFit.Fill)
      Column() {
        Image(this.current == index ? selectIcon : normalIcon).width(40).height(40)
        Text(name).fontSize(20).margin({ top: 10, bottom: 10 })
          .fontColor(this.current == index ? Color.Blue : Color.Gray)
          .fontWeight(this.current == index ? FontWeight.Bold : FontWeight.Normal)
        Divider().strokeWidth(5).color(Color.Blue)
      }.width('100%')
    }
  }

  build() {
    Tabs({barPosition: BarPosition.End,index: this.current}){
      TabContent(){
        Column(){
            ProductHome()
        }.width('100%').height('100%')
      }.tabBar(this.tabBuilder(0,'书库',$r('app.media.blue_book'),$r('app.media.gray_book')))

      TabContent(){
        Column(){
          Ranking()
        }.width('100%').height('100%')
      }.tabBar(this.tabBuilder(1,'排行榜',$r('app.media.blue_sort'),$r('app.media.gray_sort')))

      if (this.adminInfo == null) {
        TabContent(){
          Column(){
            Book()
          }.width('100%').height('100%')
        }.tabBar(this.tabBuilder(2,'书架',$r('app.media.blue_icon'),$r('app.media.gray_icon')))
      }

      TabContent(){
        Column(){
            My()
        }.width('100%').height('100%')
      }.tabBar(this.tabBuilder(this.adminInfo == null ? 3 : 2,'我的',$r('app.media.blue_face'),$r('app.media.gray_face')))

    }
    .vertical(false)
    .barMode(BarMode.Fixed)
    .barHeight(80)
    .width('100%')
    .height('100%')
    .onChange((index: number)=>{
      console.log('aa',index)
      this.current = index
    })
  }
}
