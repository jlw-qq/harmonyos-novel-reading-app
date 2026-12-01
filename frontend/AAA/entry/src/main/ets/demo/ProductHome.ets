import { BookInfo } from '../model/BookInfo'
import { Category } from '../model/Category'
import apiService from '../common/ApiService'

@Entry
@Component
export struct ProductHome {
  @State books: Array<BookInfo> = []
  @State categories: Array<Category> = []
  @State currentCategoryId: number = 0
  @State searchKeyword: string = ''
  @State page: number = 1
  @State total: number = 0
  @StorageLink('homeRefresh') @Watch('onHomeRefresh') homeRefreshKey: number = 0
  private router = this.getUIContext().getRouter()

  aboutToAppear() {
    let all: Category = new Category()
    all.id = 0
    all.name = '全部'
    all.sortOrder = -1
    this.categories = [all]
    this.loadCategories()
    this.loadBooks()
  }

  onHomeRefresh(): void {
    this.page = 1
    this.books = []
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
    apiService.getBookList(this.page, this.currentCategoryId).then((pageResult) => {
      if (this.page === 1) {
        this.books = pageResult.records
      } else {
        let records = pageResult.records
        for (let i = 0; i < records.length; i++) {
          this.books.push(records[i])
        }
      }
      this.total = pageResult.total
    }).catch(() => {})
  }

  onRefresh() {
    this.page = 1
    this.books = []
    this.loadBooks()
  }

  onLoadMore() {
    if (this.books.length >= this.total) {
      return
    }
    this.page++
    this.loadBooks()
  }

  selectCategory(categoryId: number) {
    this.currentCategoryId = categoryId
    this.page = 1
    this.books = []
    this.loadBooks()
  }

  build() {
    Column() {
      Row() {
        TextInput({ placeholder: '搜索书籍...', text: this.searchKeyword })
          .height(40).layoutWeight(1)
          .onChange((v: string) => { this.searchKeyword = v })
          .onSubmit(() => {
            let kw = this.searchKeyword
            this.searchKeyword = ''
            this.router.pushUrl({ url: 'pages/SearchPage', params: { keyword: kw } })
          })
        Button('搜索').height(40).onClick(() => {
          let kw = this.searchKeyword
          this.searchKeyword = ''
          this.router.pushUrl({ url: 'pages/SearchPage', params: { keyword: kw } })
        })
      }.width('100%').padding(10)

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
        }.listDirection(Axis.Horizontal).height(40).width('100%').padding({ left: 10 }) .scrollBar(BarState.Off)
      }

      List({ space: 12 }) {
        ForEach(this.books, (book: BookInfo) => {
          ListItem() {
            Row({ space: 12 }) {
              Image(book.coverUrl).width(80).height(110).borderRadius(4).objectFit(ImageFit.Cover)
              Column({ space: 6 }) {
                Text(book.title).fontSize(16).fontWeight(FontWeight.Bold).lineHeight(22).maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(book.status === 1 ? '已完结' : '连载中')
                  .fontSize(11).fontColor(book.status === 1 ? '#4CAF50' : '#FF9800')
                  .fontWeight(FontWeight.Medium)
                Text(book.author).fontSize(13).fontColor(Color.Gray)
                Text(book.wordCount + '字 · ' + book.viewCount + '次阅读').fontSize(13).fontColor(Color.Gray)
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            }.width('100%').padding(10).borderRadius(8).backgroundColor(Color.White)
            .onClick(() => {
              this.router.pushUrl({ url: 'pages/BookDetailPage', params: { bookId: book.id } })
            })
          }
        })
      }.width('100%').height('100%')
      .onReachEnd(() => { this.onLoadMore() })
    }.width('100%').height('100%').padding({ bottom: 80 }).backgroundColor('#ffc9e3fc')
  }
}
