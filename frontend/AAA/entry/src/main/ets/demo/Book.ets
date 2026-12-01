import { Context } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'
import apiService from '../common/ApiService'
import preferencesUtil from '../common/PreferencesUtil'
import { Category } from '../model/Category'

function statusText(s: number): string {
  if (s === 0) { return '在读' }
  if (s === 1) { return '想读' }
  if (s === 2) { return '已读完' }
  return ''
}

function statusColor(s: number): string {
  if (s === 0) { return '#4CAF50' }
  if (s === 1) { return '#FF9800' }
  if (s === 2) { return '#2196F3' }
  return '#999999'
}

@Entry
@Component
export struct Book {
  @State bookshelf: Array<Record<string, Object>> = []
  @State isLoggedIn: boolean = false
  @State categories: Array<Category> = []
  @State currentCategoryId: number = 0
  @StorageLink('bookshelfRefresh') @Watch('onBookshelfRefresh') refreshKey: number = 0
  private userId: number = 0
  private router = this.getUIContext().getRouter()
  private context = this.getUIContext().getHostContext() as Context

  aboutToAppear() {
    this.checkLoginAndLoad()
  }

  onBookshelfRefresh(): void {
    this.bookshelf = []
    this.isLoggedIn = false
    this.checkLoginAndLoad()
  }

  async checkLoginAndLoad() {
    this.userId = await preferencesUtil.getUserId(this.context)
    if (this.userId > 0) {
      this.isLoggedIn = true
      this.loadCategories()
      this.loadBookshelf()
    } else {
      this.isLoggedIn = false
      this.bookshelf = []
    }
  }

  loadCategories() {
    apiService.getCategoryList().then((data: Array<Category>) => {
      let all: Category = new Category()
      all.id = 0
      all.name = '全部'
      all.sortOrder = -1
      let merged: Array<Category> = [all]
      data.forEach((item: Category) => { merged.push(item) })
      this.categories = merged
    }).catch(() => {})
  }

  loadBookshelf() {
    apiService.getBookshelfList(this.userId).then((data: Array<Record<string, Object>>) => {
      this.bookshelf = data
    }).catch(() => {})
  }

  removeFromBookshelf(bookId: number) {
    apiService.removeFromBookshelf(this.userId, bookId).then(() => {
      let newArr: Array<Record<string, Object>> = []
      this.bookshelf.forEach((item: Record<string, Object>) => {
        if ((item['bookId'] as number) !== bookId) {
          newArr.push(item)
        }
      })
      this.bookshelf = newArr
      promptAction.showToast({ message: '已移除' })
    }).catch(() => {})
  }

  goToDetail(item: Record<string, Object>) {
    this.router.pushUrl({
      url: 'pages/BookDetailPage',
      params: { bookId: item['bookId'] as number }
    })
  }

  filteredBookshelf(): Array<Record<string, Object>> {
    if (this.currentCategoryId === 0) {
      return this.bookshelf
    }
    let result: Array<Record<string, Object>> = []
    for (let i = 0; i < this.bookshelf.length; i++) {
      if ((this.bookshelf[i]['categoryId'] as number) === this.currentCategoryId) {
        result.push(this.bookshelf[i])
      }
    }
    return result
  }

  changeStatus(item: Record<string, Object>) {
    promptAction.showActionMenu({
      title: '选择阅读状态',
      buttons: [
        { text: '在读', color: '#4CAF50' },
        { text: '想读', color: '#FF9800' },
        { text: '已读完', color: '#2196F3' }
      ]
    }).then((result) => {
      let selected = result.index
      apiService.updateBookshelfStatus(this.userId, item['bookId'] as number, selected).then(() => {
        this.loadBookshelf()
      }).catch(() => {})
    }).catch(() => {})
  }

  @Builder categoryBar() {
    if (this.categories.length > 0) {
      List({ space: 8 }) {
        ForEach(this.categories, (item: Category) => {
          ListItem() {
            Text(item.name).fontSize(14)
              .fontColor(this.currentCategoryId === item.id ? Color.Blue : Color.Gray)
              .fontWeight(this.currentCategoryId === item.id ? FontWeight.Bold : FontWeight.Normal)
              .padding({ left: 16, right: 16, top: 6, bottom: 6 })
              .borderRadius(16)
              .backgroundColor(this.currentCategoryId === item.id ? '#EEF0FF' : '#F5F5F5')
              .onClick(() => { this.currentCategoryId = item.id })
          }
        })
      }.listDirection(Axis.Horizontal).height(40).width('100%').padding({ left: 10 }).scrollBar(BarState.Off)
    }
  }

  @Builder deleteButton(bookId: number) {
    Button('移除').height('100%').width(80).backgroundColor(Color.Red).fontColor(Color.White)
      .onClick(() => { this.removeFromBookshelf(bookId) })
  }

  build() {
    Column() {
      if (!this.isLoggedIn) {
        Column({ space: 20 }) {
          Image($r('app.media.blue_icon')).width(64).height(64).margin({ top: 60 })
          Text('登录后可同步书架数据').fontSize(16).fontColor(Color.Gray)
          Button('点击登录').width(200).height(44).backgroundColor(Color.Blue)
            .onClick(() => { this.router.pushUrl({ url: 'pages/LoginPage' }) })
        }.width('100%').height('100%').alignItems(HorizontalAlign.Center)
      } else if (this.bookshelf.length === 0) {
        this.categoryBar()
        Text('书架是空的，去书城添加书籍吧').fontSize(16).fontColor(Color.Blue).margin({ top: 60 })
          .onClick(() => {
            this.router.clear()
            this.router.pushUrl({ url: 'pages/Index' })
          })
      } else if (this.currentCategoryId !== 0 && this.filteredBookshelf().length === 0) {
        this.categoryBar()
        Text('该分类暂无书籍').fontSize(16).fontColor(Color.Gray).margin({ top: 60 })
      } else {
        this.categoryBar()
        List({ space: 12 }) {
          ForEach(this.filteredBookshelf(), (item: Record<string, Object>) => {
            ListItem() {
              Row({ space: 12 }) {
                Stack() {
                  Image(item['coverUrl'] as string).width(80).height(110).borderRadius(4).objectFit(ImageFit.Cover)
                  Circle()
                    .width(22).height(22)
                    .fill(statusColor(item['status'] as number || 0) as ResourceColor)
                    .stroke(Color.White)
                    .strokeWidth(2)
                    .position({ x: 58, y: 88 })
                    .hitTestBehavior(HitTestMode.Block)
                    .onClick(() => { this.changeStatus(item) })
                }.width(80).height(110)

                Column({ space: 6 }) {
                  Text(item['bookTitle'] as string).fontSize(16).fontWeight(FontWeight.Bold).lineHeight(22).maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(item['author'] as string).fontSize(13).fontColor(Color.Gray)
                  Row({ space: 8 }) {
                    Text(statusText(item['status'] as number || 0))
                      .fontSize(12).fontColor(Color.White)
                      .backgroundColor(statusColor(item['status'] as number || 0) as ResourceColor)
                      .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                      .borderRadius(4)
                    Text('左滑移除').fontSize(12).fontColor(Color.Red)
                  }
                  Text('更新: ' + (item['updateTime'] as string || '')).fontSize(11).fontColor('#999999')
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)
              }.width('100%').padding(10).borderRadius(8).backgroundColor(Color.White)
              .onClick(() => { this.goToDetail(item) })
            }.swipeAction({ end: this.deleteButton(item['bookId'] as number) })
          })
        }.width('100%').height('100%').padding(10)
      }
    }.width('100%').height('100%').backgroundColor('#ffffffff').padding({ bottom: 80 })
  }
}
