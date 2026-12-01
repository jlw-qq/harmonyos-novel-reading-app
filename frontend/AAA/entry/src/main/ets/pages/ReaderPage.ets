import { Context } from '@kit.AbilityKit'
import { promptAction } from '@kit.ArkUI'
import { Chapter } from '../model/Chapter'
import apiService from '../common/ApiService'
import preferencesUtil from '../common/PreferencesUtil'

enum ReadingMode {
  SCROLL = 0,
  SWIPE = 1
}

@Entry
@Component
struct ReaderPage {
  @State currentChapter: Chapter = new Chapter()
  @State chapterList: Array<Chapter> = []
  @State currentIndex: number = 0
  @State isLoading: boolean = true
  @State isMenuVisible: boolean = false
  @State fontSize: number = 16
  @State fontColor: string = '#333333'
  @State bgColor: string = '#F5F5F5'
  @State progress: number = 0
  @State scrollPosition: number = 0
  @State showChapterList: boolean = false
  @State readingMode: ReadingMode = ReadingMode.SCROLL
  @State virtualPages: string[] = []
  @State currentPage: number = 0
  @State pageCount: number = 0
  private bookId: number = 0
  private userId: number = 0
  private bookTitle: string = ''
  private startChapterId: number = 0
  private startScrollPosition: number = 0
  private scrollOffset: number = 0
  private touchStartX: number = 0
  private touchStartY: number = 0
  private router = this.getUIContext().getRouter()
  private context = this.getUIContext().getHostContext() as Context
  private scroller: Scroller = new Scroller()
  private swiperController: SwiperController = new SwiperController()
  private progressTimerId: number = -1
  private contentColumnHeight: number = 0
  private scrollViewHeight: number = 0

  aboutToAppear() {
    this.chapterList = []
    let params = this.router.getParams() as Record<string, Object>
    if (params['bookId']) {
      this.bookId = params['bookId'] as number
      this.userId = (params['userId'] as number) || 0
      this.bookTitle = (params['bookTitle'] as string) || ''
      this.startChapterId = params['chapterId'] as number || 0
      this.startScrollPosition = params['scrollPosition'] as number || 0
      const rm = params['readingMode'] as number
      if (rm === 1) {
        this.readingMode = ReadingMode.SWIPE
      }
      if (this.userId <= 0) {
        promptAction.showToast({ message: '请先登录' })
        this.router.back()
        return
      }
      this.loadProgressFromServer()
    }
  }

  onPageShow() {
    this.startProgressTimer()
  }

  onPageHide() {
    this.stopProgressTimer()
    this.doSaveScrollPosition()
  }

  loadProgressFromServer(): void {
    if (this.userId <= 0 || this.bookId <= 0) {
      this.loadChapterList()
      return
    }
    apiService.getReadingProgress(this.userId, this.bookId).then((data: Object) => {
      if (data) {
        const d = data as Record<string, Object>
        const svChapterId = d['chapterId'] as number || 0
        const svScrollPos = d['scrollPosition'] as number || 0
        if (svChapterId > 0) {
          this.startChapterId = svChapterId
          if (svScrollPos > 0) {
            this.startScrollPosition = svScrollPos
          }
        }
      }
      this.loadChapterList()
    }).catch(() => {
      this.loadChapterList()
    })
  }

  loadChapterList(): void {
    this.isLoading = true
    apiService.getChapterList(this.bookId).then((chapters: Array<Chapter>) => {
      this.chapterList = chapters
      if (this.chapterList.length > 0) {
        let startIndex = 0
        if (this.startChapterId > 0) {
          for (let i = 0; i < this.chapterList.length; i++) {
            if (this.chapterList[i].id === this.startChapterId) {
              startIndex = i
              break
            }
          }
        }
        this.currentIndex = startIndex
        this.loadContent()
      }
    }).catch(() => {
      this.isLoading = false
      promptAction.showToast({ message: '加载章节列表失败' })
    })
  }

  loadContent(goToLastPage?: boolean): void {
    if (!this.chapterList || this.chapterList.length === 0) {
      return
    }
    this.isLoading = true
    this.scrollOffset = 0
    this.currentPage = 0
    let chapter = this.chapterList[this.currentIndex]
    apiService.getChapterDetail(chapter.id, this.bookId).then((ch: Chapter) => {
      this.currentChapter = ch
      this.isLoading = false
      this.splitContentToPages()
      this.updateProgress()
      if (goToLastPage && this.readingMode === ReadingMode.SWIPE) {
        this.currentPage = Math.max(this.pageCount - 1, 0)
      } else if (this.startScrollPosition > 0 && this.currentIndex === this.findStartIndex() && this.startChapterId > 0) {
        if (this.readingMode === ReadingMode.SWIPE) {
          const targetPage = Math.round(this.startScrollPosition * (this.pageCount - 1))
          this.currentPage = Math.max(0, Math.min(targetPage, this.pageCount - 1))
          this.startScrollPosition = 0
        } else {
          const pos = this.startScrollPosition
          this.startScrollPosition = 0
          setTimeout(() => {
            const maxY = Math.max(1, this.contentColumnHeight - this.scrollViewHeight)
            this.scroller.scrollTo({ xOffset: 0, yOffset: pos * maxY })
          }, 100)
        }
      } else {
        if (this.readingMode === ReadingMode.SCROLL) {
          this.scroller.scrollTo({ xOffset: 0, yOffset: 0 })
        }
      }
    }).catch(() => {
      this.isLoading = false
      promptAction.showToast({ message: '加载章节内容失败' })
    })
  }

  findStartIndex(): number {
    for (let i = 0; i < this.chapterList.length; i++) {
      if (this.chapterList[i].id === this.startChapterId) {
        return i
      }
    }
    return 0
  }

  updateProgress(): void {
    if (this.readingMode === ReadingMode.SWIPE) {
      if (this.pageCount > 1) {
        this.scrollPosition = this.currentPage / (this.pageCount - 1)
        this.progress = this.scrollPosition * 100
      }
    }
  }

  saveProgress(): void {
    if (this.currentChapter && this.currentChapter.id) {
      preferencesUtil.saveReadingProgress(this.context, this.bookId, this.currentChapter.id, 0)
    }
  }

  doSaveScrollPosition(): void {
    let sp = 0
    if (this.readingMode === ReadingMode.SCROLL) {
      const offset = this.scroller.currentOffset()
      const maxY = Math.max(1, this.contentColumnHeight - this.scrollViewHeight)
      sp = Math.min(1, Math.max(0, offset.yOffset / maxY))
    } else if (this.pageCount > 1) {
      sp = this.currentPage / (this.pageCount - 1)
    }
    if (this.currentChapter && this.currentChapter.id) {
      preferencesUtil.saveReadingProgress(this.context, this.bookId, this.currentChapter.id, sp, undefined, this.readingMode)
      if (this.userId > 0) {
        apiService.saveReadingProgress(this.userId, this.bookId, this.currentChapter.id, Math.round(sp * 100), sp)
          .catch(() => {})
      }
    }
  }

  prevChapter(): void {
    if (this.currentIndex > 0) {
      this.doSaveScrollPosition()
      this.stopProgressTimer()
      this.currentIndex--
      this.loadContent()
      this.startProgressTimer()
    } else {
      promptAction.showToast({ message: '已经是第一章了' })
    }
  }

  nextChapter(): void {
    if (this.currentIndex < this.chapterList.length - 1) {
      this.doSaveScrollPosition()
      this.stopProgressTimer()
      this.currentIndex++
      this.loadContent()
      this.startProgressTimer()
    } else {
      promptAction.showToast({ message: '已经是最后一章了' })
    }
  }

  prevChapterGoLast(): void {
    if (this.currentIndex > 0) {
      this.doSaveScrollPosition()
      this.stopProgressTimer()
      this.currentIndex--
      this.loadContent(true)
      this.startProgressTimer()
    } else {
      promptAction.showToast({ message: '已经是第一章了' })
    }
  }

  scrollToTop(): void {
    if (this.scroller) {
      this.scroller.scrollTo({ xOffset: 0, yOffset: 0 })
    }
  }

  toggleMenu(): void {
    this.isMenuVisible = !this.isMenuVisible
  }

  toggleChapterList(): void {
    this.showChapterList = !this.showChapterList
  }

  jumpToChapter(index: number): void {
    if (index >= 0 && index < this.chapterList.length && index !== this.currentIndex) {
      this.doSaveScrollPosition()
      this.stopProgressTimer()
      this.currentIndex = index
      this.showChapterList = false
      this.isMenuVisible = false
      this.loadContent()
      this.startProgressTimer()
    }
  }

  isCurrentChapter(chapter: Chapter): boolean {
    if (this.currentIndex < 0 || this.currentIndex >= this.chapterList.length) {
      return false
    }
    return chapter.id === this.chapterList[this.currentIndex].id
  }

  findChapterIndex(chapter: Chapter): number {
    for (let i = 0; i < this.chapterList.length; i++) {
      if (this.chapterList[i].id === chapter.id) {
        return i
      }
    }
    return 0
  }

  changeFontSize(delta: number): void {
    let oldPos = 0
    if (this.readingMode === ReadingMode.SWIPE && this.pageCount > 1) {
      oldPos = this.currentPage / (this.pageCount - 1)
    } else {
      const offset = this.scroller.currentOffset()
      const maxY = Math.max(1, this.contentColumnHeight - this.scrollViewHeight)
      oldPos = Math.min(1, Math.max(0, offset.yOffset / maxY))
    }
    this.fontSize = Math.max(12, Math.min(24, this.fontSize + delta))
    if (this.readingMode === ReadingMode.SWIPE) {
      this.splitContentToPages()
      if (this.pageCount > 1) {
        this.currentPage = Math.max(0, Math.min(this.pageCount - 1, Math.round(oldPos * (this.pageCount - 1))))
      }
    }
  }

  changeTheme(theme: string): void {
    if (theme === 'light') {
      this.bgColor = '#F5F5F5'
      this.fontColor = '#333333'
    } else if (theme === 'dark') {
      this.bgColor = '#1A1A1A'
      this.fontColor = '#CCCCCC'
    } else if (theme === 'yellow') {
      this.bgColor = '#FDF5E6'
      this.fontColor = '#5A4A3A'
    }
  }

  goBack(): void {
    this.router.back()
  }

  getCurrentTime(): string {
    let now = new Date()
    return now.getHours().toString().padStart(2, '0') + ':' + now.getMinutes().toString().padStart(2, '0')
  }

  // ============ 双模式阅读 ============

  toggleReadingMode(): void {
    if (this.readingMode === ReadingMode.SCROLL) {
      this.readingMode = ReadingMode.SWIPE
      this.splitContentToPages()
      if (this.pageCount > 1) {
        this.currentPage = Math.round(this.scrollPosition * (this.pageCount - 1))
      }
    } else {
      this.readingMode = ReadingMode.SCROLL
      setTimeout(() => {
        const maxY = Math.max(1, this.contentColumnHeight - this.scrollViewHeight)
        this.scroller.scrollTo({ xOffset: 0, yOffset: this.scrollPosition * maxY })
      }, 100)
    }
  }

  splitContentToPages(): void {
    const content = this.currentChapter.content || ''
    if (!content) {
      this.virtualPages = ['']
      this.pageCount = 1
      this.currentPage = 0
      return
    }
    const charsPerPage = this.calcCharsPerPage()
    const pages: string[] = []
    for (let i = 0; i < content.length; i += charsPerPage) {
      pages.push(content.substring(i, Math.min(i + charsPerPage, content.length)))
    }
    if (pages.length === 0) pages.push('')
    this.virtualPages = pages
    this.pageCount = pages.length
    if (this.currentPage >= this.pageCount) {
      this.currentPage = this.pageCount - 1
    }
  }

  calcCharsPerPage(): number {
    const availWidth = 320
    const availHeight = 520
    const charsPerLine = Math.max(1, Math.floor(availWidth / this.fontSize))
    const linesPerPage = Math.max(1, Math.floor(availHeight / (this.fontSize * 1.8)))
    return charsPerLine * linesPerPage
  }

  getCurrentScrollPosition(): number {
    if (this.readingMode === ReadingMode.SWIPE) {
      if (this.pageCount <= 1) return 0
      return this.currentPage / (this.pageCount - 1)
    }
    const maxY = Math.max(1, this.contentColumnHeight - this.scrollViewHeight)
    return Math.min(1, Math.max(0, this.scrollOffset / maxY))
  }

  // ============ 进度定时上报 ============

  startProgressTimer(): void {
    this.stopProgressTimer()
    this.progressTimerId = setInterval(() => {
      this.reportProgress()
    }, 5000)
  }

  stopProgressTimer(): void {
    if (this.progressTimerId >= 0) {
      clearInterval(this.progressTimerId)
      this.progressTimerId = -1
    }
  }

  reportProgress(): void {
    if (this.isLoading || !this.currentChapter || !this.currentChapter.id || this.userId <= 0) {
      return
    }
    let sp = 0
    if (this.readingMode === ReadingMode.SCROLL) {
      const offset = this.scroller.currentOffset()
      const maxY = Math.max(1, this.contentColumnHeight - this.scrollViewHeight)
      sp = Math.min(1, Math.max(0, offset.yOffset / maxY))
    } else if (this.pageCount > 1) {
      sp = this.currentPage / (this.pageCount - 1)
    }
    apiService.saveReadingProgress(this.userId, this.bookId, this.currentChapter.id,
      Math.round(Math.min(1, Math.max(0, sp)) * 100), Math.min(1, Math.max(0, sp)))
      .catch(() => {})
  }

  // ============ 构建 UI ============

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          LoadingProgress().width(40).height(40).color(Color.Blue)
        } else {
          if (this.readingMode === ReadingMode.SWIPE) {
            Column() {
              Text(this.currentChapter.title || '第' + (this.currentIndex + 1) + '章')
                .fontSize(this.fontSize + 4).fontWeight(FontWeight.Bold)
                .fontColor(this.fontColor as ResourceColor)
                .width('100%').textAlign(TextAlign.Center)
                .padding({ top: 20, bottom: 16 })
              Swiper(this.swiperController) {
                ForEach(this.virtualPages, (pageText: string) => {
                  Text(pageText)
                    .fontSize(this.fontSize).fontColor(this.fontColor as ResourceColor)
                    .lineHeight(this.fontSize * 1.8).width('100%').height('100%')
                    .textAlign(TextAlign.Start).letterSpacing(0.5)
                    .padding({ left: 20, right: 20, bottom: 20 })
                })
              }
              .loop(false)
              .index(this.currentPage)
              .indicator(false)
              .onChange((index: number) => {
                if (index !== this.currentPage) {
                  this.currentPage = index
                  if (this.pageCount > 1) {
                    this.scrollPosition = this.currentPage / (this.pageCount - 1)
                    this.progress = this.scrollPosition * 100
                  }
                  this.reportProgress()
                }
              })
              .width('100%').layoutWeight(1)
              .backgroundColor(this.bgColor as ResourceColor)
              .onClick(() => { this.toggleMenu() })
              .onTouch((event: TouchEvent) => {
                if (this.readingMode === ReadingMode.SWIPE) {
                  if (event.type === TouchType.Down) {
                    this.touchStartX = event.touches[0].x
                    this.touchStartY = event.touches[0].y
                  } else if (event.type === TouchType.Up) {
                    let dx = event.changedTouches[0].x - this.touchStartX
                    let dy = event.changedTouches[0].y - this.touchStartY
                    if (Math.abs(dx) > Math.abs(dy) && Math.abs(dx) > 40) {
                      if (dx > 0 && this.currentPage === 0 && this.currentIndex > 0) {
                        this.prevChapterGoLast()
                      } else if (dx < 0 && this.currentPage === this.virtualPages.length - 1 && this.currentIndex < this.chapterList.length - 1) {
                        this.nextChapter()
                      }
                    }
                  }
                }
              })
              Row() {
                Text('第 ' + (this.currentPage + 1) + '/' + this.virtualPages.length + ' 页 · ' + Math.round((this.currentPage + 1) / this.virtualPages.length * 100) + '%')
                  .fontSize(13).fontColor('#666666')
                Blank()
                Text(this.getCurrentTime()).fontSize(12).fontColor('#999999')
              }.width('100%').height(44).backgroundColor('#F0F0F0')
              .padding({ left: 20, right: 20 }).alignItems(VerticalAlign.Center)
            }.width('100%').height('100%')
          } else {
            Column() {
              Scroll(this.scroller) {
                Column() {
                  Text(this.currentChapter.title || '第' + (this.currentIndex + 1) + '章')
                    .fontSize(this.fontSize + 4).fontWeight(FontWeight.Bold)
                    .fontColor(this.fontColor as ResourceColor)
                    .width('100%').textAlign(TextAlign.Center)
                    .padding({ top: 20, bottom: 16 })

                  Text(this.currentChapter.content || '暂无内容')
                    .fontSize(this.fontSize).fontColor(this.fontColor as ResourceColor)
                    .lineHeight(this.fontSize * 1.8).width('100%')
                    .padding({ bottom: 20 }).textAlign(TextAlign.Start).letterSpacing(0.5)
                }.padding({ left: 20, right: 20 })
                .onAreaChange((oldValue: Area, newValue: Area) => {
                  this.contentColumnHeight = newValue.height as number
                })
              }.width('100%').layoutWeight(1).backgroundColor(this.bgColor as ResourceColor).scrollBar(BarState.Off)
              .onAreaChange((oldValue: Area, newValue: Area) => {
                this.scrollViewHeight = newValue.height as number
              })
              .onDidScroll(() => {
                const offset = this.scroller.currentOffset()
                this.scrollOffset = offset.yOffset
                const maxY = Math.max(1, this.contentColumnHeight - this.scrollViewHeight)
                this.scrollPosition = Math.min(1, Math.max(0, offset.yOffset / maxY))
                this.progress = this.scrollPosition * 100
                if (this.currentChapter && this.currentChapter.id) {
                  preferencesUtil.saveReadingProgress(this.context, this.bookId, this.currentChapter.id, this.scrollPosition, undefined, this.readingMode)
                }
              })
              .onClick(() => { this.toggleMenu() })

              Row() {
                Row({ space: 2 }) {
                  Row()
                    .width(this.progress + '%')
                    .height(12).backgroundColor('#FF4A90D9').borderRadius(6)
                }
                .width(60).height(12).backgroundColor('#334A90D9').borderRadius(6)

                Text(Math.round(this.progress) + '%')
                  .fontSize(13).fontColor('#999999').margin({ left: 8 })

                Blank()

                Text(this.getCurrentTime()).fontSize(12).fontColor('#999999')
              }.width('100%').height(40)
              .padding({ left: 16, right: 16 }).alignItems(VerticalAlign.Center)
            }.width('100%').height('100%')
          }
        }

      }.width('100%').height('100%').backgroundColor(this.bgColor as ResourceColor)

      if (this.isMenuVisible) {
        Column() {
          Row() {
            Button('返回').backgroundColor(Color.Transparent).fontColor('#333333')
              .onClick(() => { this.goBack() })
            Text(this.bookTitle).fontSize(18).fontWeight(FontWeight.Medium)
              .fontColor('#333333').layoutWeight(1).textAlign(TextAlign.Center)
            Button('目录').backgroundColor(Color.Transparent).fontColor('#333333')
              .onClick(() => { this.toggleChapterList() })
          }.width('100%').height(56).backgroundColor('rgba(255,255,255,0.95)')
          .padding({ left: 16, right: 16 })
        }.position({ x: 0, y: 0 }).width('100%')
      }

      if (this.isMenuVisible) {
        Column() {
          Text('阅读设置').fontSize(18).fontWeight(FontWeight.Bold).margin({ bottom: 16 })

          Row() {
            Text('阅读模式').fontSize(16).layoutWeight(1)
            Row({ space: 8 }) {
              Button('滚动')
                .width(60).height(36).fontSize(14)
                .backgroundColor(this.readingMode === ReadingMode.SCROLL ? '#4A90D9' : '#E0E0E0')
                .fontColor(this.readingMode === ReadingMode.SCROLL ? Color.White : '#333333')
                .onClick(() => { if (this.readingMode !== ReadingMode.SCROLL) this.toggleReadingMode() })
              Button('翻页')
                .width(60).height(36).fontSize(14)
                .backgroundColor(this.readingMode === ReadingMode.SWIPE ? '#4A90D9' : '#E0E0E0')
                .fontColor(this.readingMode === ReadingMode.SWIPE ? Color.White : '#333333')
                .onClick(() => { if (this.readingMode !== ReadingMode.SWIPE) this.toggleReadingMode() })
            }
          }.width('100%').margin({ bottom: 12 })

          Row() {
            Text('字体大小').fontSize(16).layoutWeight(1)
            Row() {
              Button('-').width(32).height(32).fontSize(20)
                .onClick(() => { this.changeFontSize(-2) })
              Text(this.fontSize + '').fontSize(16).width(40).textAlign(TextAlign.Center)
              Button('+').width(32).height(32).fontSize(20)
                .onClick(() => { this.changeFontSize(2) })
            }
          }.width('100%').margin({ bottom: 12 })

          Row() {
            Text('主题').fontSize(16).layoutWeight(1)
            Row({ space: 8 }) {
              Button('日间').width(60).height(36).fontSize(14)
                .backgroundColor('#F5F5F5').fontColor('#333333')
                .onClick(() => { this.changeTheme('light') })
              Button('夜间').width(60).height(36).fontSize(14)
                .backgroundColor('#1A1A1A').fontColor('#CCCCCC')
                .onClick(() => { this.changeTheme('dark') })
              Button('护眼').width(60).height(36).fontSize(14)
                .backgroundColor('#FDF5E6').fontColor('#5A4A3A')
                .onClick(() => { this.changeTheme('yellow') })
            }
          }.width('100%').margin({ bottom: 16 })

          Row({ space: 16 }) {
            Button('上一章').width(120).height(40).fontSize(15)
              .backgroundColor('#4A90D9').fontColor(Color.White).borderRadius(20)
              .onClick(() => { this.prevChapter(); this.toggleMenu() })
            Button('下一章').width(120).height(40).fontSize(15)
              .backgroundColor('#4A90D9').fontColor(Color.White).borderRadius(20)
              .onClick(() => { this.nextChapter(); this.toggleMenu() })
          }.width('100%').justifyContent(FlexAlign.Center)
        }.width('100%').padding(20).backgroundColor('rgba(255,255,255,0.95)')
        .borderRadius({ topLeft: 16, topRight: 16 })
        .position({ x: 0, y: '70%' }).onClick(() => {})
      }

      if (!this.isLoading && this.isMenuVisible) {
        Text('阅读进度: ' + Math.round(this.progress) + '%')
          .fontSize(12).fontColor('rgba(0,0,0,0.5)')
          .position({ x: 20, y: '87%' })
          .visibility(this.isMenuVisible ? Visibility.Visible : Visibility.Hidden)
      }

      if (this.showChapterList) {
        Stack() {
          Column().width('100%').height('100%').backgroundColor('rgba(0,0,0,0.5)')
            .onClick(() => { this.showChapterList = false })

          Column() {
            Row() {
              Text('目录').fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1)
              Button('关闭').backgroundColor(Color.Transparent).fontColor('#4A90D9')
                .fontSize(16).onClick(() => { this.showChapterList = false })
            }.width('100%').padding(16)

            List() {
              ForEach(this.chapterList, (chapter: Chapter) => {
                ListItem() {
                  Text(chapter.title || '第' + (this.findChapterIndex(chapter) + 1) + '章')
                    .fontSize(16)
                    .fontColor(this.isCurrentChapter(chapter) ? '#4A90D9' : '#333333')
                    .fontWeight(this.isCurrentChapter(chapter) ? FontWeight.Bold : FontWeight.Normal)
                    .padding({ top: 12, bottom: 12, left: 16, right: 16 })
                    .width('100%')
                    .backgroundColor(this.isCurrentChapter(chapter) ? 'rgba(74,144,217,0.1)' : Color.Transparent)
                    .onClick(() => { this.jumpToChapter(this.findChapterIndex(chapter)) })
                }
              })
            }.width('100%').layoutWeight(1)
          }.width('100%').height('80%').backgroundColor(Color.White)
          .borderRadius({ topLeft: 16, topRight: 16 })
          .position({ x: 0, y: '20%' })
        }.width('100%').height('100%').position({ x: 0, y: 0 })
      }
    }.width('100%').height('100%')
    .onClick((event: ClickEvent) => {
      if (this.isMenuVisible) {
        this.toggleMenu()
      }
    })
  }
}
