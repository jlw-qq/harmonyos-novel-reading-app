import { Category } from '../model/Category'
import { BookInfo } from '../model/BookInfo'
import apiService from '../common/ApiService'

@Entry
@Component
struct CategoryPage {
  @State categories: Array<Category> = []
  @State selectedCategoryId: number = 0
  @State books: Array<BookInfo> = []
  @State page: number = 1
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
    apiService.getBookList(this.page, this.selectedCategoryId).then((pageResult) => {
      let records = pageResult.records || []
      if (this.page === 1) {
        this.books = records
      } else {
        records.forEach((item: BookInfo) => {
          this.books.push(item)
        })
      }
    }).catch(() => {})
  }

  selectCategory(id: number) {
    this.selectedCategoryId = id
    this.page = 1
    this.books = []
    this.loadBooks()
  }

  build() {
    Column() {
      Text('分类浏览').fontSize(20).fontWeight(FontWeight.Bold).margin({ top: 10, bottom: 10 })

      if (this.categories.length > 0) {
        List({ space: 8 }) {
          ForEach(this.categories, (item: Category) => {
            ListItem() {
              Text(item.name).fontSize(14)
                .fontColor(this.selectedCategoryId === item.id ? Color.Blue : Color.Gray)
                .fontWeight(this.selectedCategoryId === item.id ? FontWeight.Bold : FontWeight.Normal)
                .padding({ left: 20, right: 20, top: 8, bottom: 8 }).borderRadius(20)
                .backgroundColor(this.selectedCategoryId === item.id ? '#EEF0FF' : '#F5F5F5')
                .onClick(() => this.selectCategory(item.id))
            }
          })
        }.listDirection(Axis.Horizontal).height(44).width('100%').padding({ left: 10 })
      }

      List({ space: 12 }) {
        ForEach(this.books, (book: BookInfo) => {
          ListItem() {
            Row({ space: 12 }) {
              Image(book.coverUrl).width(80).height(110).borderRadius(4).objectFit(ImageFit.Cover)
              Column({ space: 6 }) {
                Text(book.title).fontSize(16).fontWeight(FontWeight.Bold).lineHeight(22).maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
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
      .onReachEnd(() => {
        this.page++
        this.loadBooks()
      })
    }.width('100%').height('100%').padding(10)
  }
}
