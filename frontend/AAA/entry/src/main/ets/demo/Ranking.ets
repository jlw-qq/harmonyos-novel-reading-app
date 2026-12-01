import { BookInfo } from '../model/BookInfo'
import { Category } from '../model/Category'
import apiService from '../common/ApiService'

class RankedBook {
  rank: number = 0
  book: BookInfo = new BookInfo()
}

@Entry
@Component
export struct Ranking {
  @State rankedBooks: Array<RankedBook> = []
  @State categories: Array<Category> = []
  @State currentCategoryId: number = 0
  @State page: number = 1
  @State total: number = 0
  @StorageLink('homeRefresh') @Watch('onHomeRefresh') homeRefreshKey: number = 0
  private router = this.getUIContext().getRouter()

  onHomeRefresh(): void {
    this.page = 1
    this.rankedBooks = []
    this.loadBooks()
  }

  aboutToAppear() {
    let all: Category = new Category()
    all.id = 0
    all.name = '全部'
    all.sortOrder = -1
    this.categories = [all]
    this.loadCategories()
    this.loadBooks()
  }

  loadCategories() {
    apiService.getCategoryList().then((data: Array<Category>) => {
      let merged: Array<Category> = [this.categories[0]]
      data.forEach((item: Category) => {
        merged.push(item)
      })
      this.categories = merged
    }).catch(() => {})
  }

  loadBooks() {
    apiService.getBookRank(this.page, this.currentCategoryId).then((pageResult) => {
      if (this.page === 1) {
        this.rankedBooks = []
      }
      let records = pageResult.records
      for (let i = 0; i < records.length; i++) {
        let rb = new RankedBook()
        rb.rank = this.rankedBooks.length + 1
        rb.book = records[i]
        this.rankedBooks.push(rb)
      }
      this.total = pageResult.total
    }).catch(() => {})
  }

  onLoadMore() {
    if (this.rankedBooks.length >= this.total) {
      return
    }
    this.page++
    this.loadBooks()
  }

  selectCategory(categoryId: number) {
    this.currentCategoryId = categoryId
    this.page = 1
    this.rankedBooks = []
    this.loadBooks()
  }

  @Builder rankBadge(rank: number) {
    if (rank === 1) {
      Text('🥇').fontSize(22).width(30).textAlign(TextAlign.Center)
    } else if (rank === 2) {
      Text('🥈').fontSize(22).width(30).textAlign(TextAlign.Center)
    } else if (rank === 3) {
      Text('🥉').fontSize(22).width(30).textAlign(TextAlign.Center)
    } else {
      Text(rank.toString()).fontSize(15).fontColor(Color.Gray).width(30).textAlign(TextAlign.Center)
    }
  }

  build() {
    Column() {
      Text('热门排行榜').fontSize(20).fontWeight(FontWeight.Bold).margin({ top: 10, bottom: 10 })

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
                .onClick(() => this.selectCategory(item.id))
            }
          })
        }.listDirection(Axis.Horizontal).height(40).width('100%').padding({ left: 10 }).scrollBar(BarState.Off)
      }

      List({ space: 12 }) {
        ForEach(this.rankedBooks, (rb: RankedBook) => {
          ListItem() {
            Row({ space: 8 }) {
              this.rankBadge(rb.rank)
              Image(rb.book.coverUrl).width(72).height(100).borderRadius(4).objectFit(ImageFit.Cover)
              Column({ space: 4 }) {
                Text(rb.book.title).fontSize(16).fontWeight(FontWeight.Bold).lineHeight(22).maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(rb.book.author).fontSize(13).fontColor(Color.Gray)
                Text(rb.book.wordCount + '字 · ' + rb.book.viewCount + '次阅读').fontSize(12).fontColor(Color.Gray)
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            }.width('100%').padding(10).borderRadius(8).backgroundColor(Color.White)
            .onClick(() => {
              this.router.pushUrl({ url: 'pages/BookDetailPage', params: { bookId: rb.book.id } })
            })
          }
        })
      }.width('100%').height('100%')
      .onReachEnd(() => { this.onLoadMore() })
    }.width('100%').height('100%').padding({ bottom: 80 })
  }
}
