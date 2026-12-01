import { Context } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'
import { BookInfo } from '../model/BookInfo'
import { ReadingProgress } from '../common/PreferencesUtil'
import apiService from '../common/ApiService'
import preferencesUtil from '../common/PreferencesUtil'

@Entry
@Component
struct BookDetailPage {
  @State book: BookInfo = new BookInfo()
  @State isLoading: boolean = true
  @State isInShelf: boolean = false
  @State readStatus: number = 0
  @State hasLocalProgress: boolean = false
  private bookId: number = 0
  private userId: number = 0
  private router = this.getUIContext().getRouter()
  private context = this.getUIContext().getHostContext() as Context

  aboutToAppear() {
    let params = this.router.getParams() as Record<string, Object>
    if (params['bookId']) {
      this.bookId = params['bookId'] as number
      this.loadDetail()
      this.loadUserIdAndCheckShelf()
    }
  }

  onPageShow() {
    this.getReadStatus()
  }

  async loadUserIdAndCheckShelf() {
    this.userId = await preferencesUtil.getUserId(this.context)
    if (this.userId > 0) {
      this.checkShelfInList()
      this.getReadStatus()
    }
  }

  async getReadStatus() {
    if (this.userId <= 0 || this.bookId <= 0) return
    try {
      let status = await apiService.getReadStatus(this.userId, this.bookId)
      this.readStatus = status
    } catch {
      this.readStatus = 0
    }
    this.checkLocalProgress()
  }

  async checkLocalProgress() {
    if (this.bookId <= 0) return
    try {
      let progress = await preferencesUtil.getReadingProgress(this.context, this.bookId)
      this.hasLocalProgress = progress.chapterId > 0 || progress.pageNo > 1 || progress.scrollPosition > 0
    } catch {
      this.hasLocalProgress = false
    }
  }

  checkShelfInList() {
    apiService.getBookshelfList(this.userId).then((data: Array<Record<string, Object>>) => {
      let found = false
      for (let i = 0; i < data.length; i++) {
        let item = data[i]
        if ((item['bookId'] as number) === this.bookId) {
          found = true
          break
        }
      }
      this.isInShelf = found
    }).catch(() => {})
  }

  loadDetail() {
    this.isLoading = true
    apiService.getBookDetail(this.bookId).then((book: BookInfo) => {
      if (book) {
        this.book = book
      }
      this.isLoading = false
    }).catch(() => {
      this.isLoading = false
    })
  }

  async goToReading() {
    if (this.userId <= 0) {
      promptAction.showToast({ message: '请先登录' })
      this.router.pushUrl({ url: 'pages/LoginPage' })
      return
    }
    if (this.readStatus === 0) {
      try {
        await apiService.startReading(this.userId, this.bookId, 1)
        this.readStatus = 1
      } catch {}
    }
    apiService.bookView(this.bookId).then(() => {
      AppStorage.set<number>('homeRefresh', Date.now())
      AppStorage.set<number>('bookshelfRefresh', Date.now())
    }).catch(() => {})
    this.navigateToReader()
  }

  navigateToReader() {
    preferencesUtil.getReadingProgress(this.context, this.bookId).then((progress: ReadingProgress) => {
      this.router.pushUrl({
        url: 'pages/ReaderPage',
        params: {
          bookId: this.bookId,
          userId: this.userId,
          bookTitle: this.book.title,
          chapterId: progress.chapterId,
          scrollPosition: progress.scrollPosition,
          pageNo: progress.pageNo,
          readingMode: progress.readingMode as number
        }
      })
    }).catch(() => {
      this.router.pushUrl({
        url: 'pages/ReaderPage',
        params: {
          bookId: this.bookId,
          userId: this.userId,
          bookTitle: this.book.title,
          chapterId: 0,
          scrollPosition: 0,
          pageNo: 1,
          readingMode: 0
        }
      })
    })
  }

  addToBookshelf() {
    if (this.isInShelf) {
      promptAction.showToast({ message: '已在书架' })
      return
    }
    if (this.userId <= 0) {
      this.router.pushUrl({ url: 'pages/LoginPage' })
      return
    }
    apiService.addToBookshelf(this.userId, this.bookId).then((success: boolean) => {
      if (success) {
        this.isInShelf = true
        AppStorage.set<number>('bookshelfRefresh', Date.now())
        promptAction.showToast({ message: '已加入书架' })
      } else {
        promptAction.showToast({ message: '加入失败' })
      }
    }).catch(() => {
      promptAction.showToast({ message: '加入失败' })
    })
  }

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          LoadingProgress().width(32).height(32).margin({ top: 80 })
        } else {
          Scroll() {
            Column({ space: 16 }) {
              Image(this.book.coverUrl).width(160).height(220).borderRadius(8).objectFit(ImageFit.Cover).margin({ top: 20 })
              Text(this.book.title).fontSize(22).fontWeight(FontWeight.Bold)
              Text(this.book.author).fontSize(15).fontColor(Color.Gray)
              Text(this.book.wordCount + '字 · ' + this.book.viewCount + '次阅读').fontSize(16).fontColor(Color.Gray)
              Divider()
              Text('简介').fontSize(16).fontWeight(FontWeight.Bold).alignSelf(ItemAlign.Start)
              Text(this.book.description || '暂无简介').fontSize(14).fontColor(Color.Gray).lineHeight(22)
              Column({ space: 10 }) {
                Button(this.hasLocalProgress ? '继续阅读' : '开始阅读').width('90%').height(48).backgroundColor(Color.Red).fontColor(Color.White)
                  .onClick(() => { this.goToReading() })
                if (this.isInShelf) {
                  Button('已在书架').width('90%').height(48).backgroundColor('#CCCCCC').fontColor(Color.White)
                } else {
                  Button('加入书架').width('90%').height(48).backgroundColor(Color.Blue).fontColor(Color.White)
                    .onClick(() => { this.addToBookshelf() })
                }
              }.width('100%').justifyContent(FlexAlign.Center).padding({ top: 10 })
            }.width('100%').alignItems(HorizontalAlign.Center).padding({ left: 20, right: 20, bottom: 40 })
          }.width('100%').height('100%')
        }
      }.width('100%').height('100%')

      Button('← 返回').backgroundColor('rgba(255,255,255,0.9)').fontColor('#333333')
        .fontSize(15).borderRadius(20).padding({ left: 12, right: 12 })
        .position({ x: 16, y: 40 }).onClick(() => { this.router.back() })
    }.width('100%').height('100%')
  }
}
