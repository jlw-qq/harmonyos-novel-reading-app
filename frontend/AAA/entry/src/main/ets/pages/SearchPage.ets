import { BookInfo } from '../model/BookInfo'
import apiService from '../common/ApiService'

@Entry
@Component
struct SearchPage {
  @State keyword: string = ''
  @State books: Array<BookInfo> = []
  @State hasSearched: boolean = false
  private router = this.getUIContext().getRouter()

  aboutToAppear() {
    let params = this.router.getParams() as Record<string, Object>
    if (params['keyword']) {
      this.keyword = params['keyword'] as string
      this.doSearch()
    }
  }

  doSearch() {
    if (!this.keyword.trim()) {
      return
    }
    this.hasSearched = true
    apiService.searchBooks(this.keyword.trim()).then((data: Array<BookInfo>) => {
      this.books = data || []
    }).catch(() => {})
  }

  build() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        TextInput({ placeholder: '输入书名或作者...', text: this.keyword })
          .height(44).layoutWeight(1)
          .onChange((v: string) => { this.keyword = v })
          .onSubmit(() => { this.doSearch() })

        Button('×').height(44).width(44).fontSize(20).fontColor(Color.Gray).backgroundColor(Color.White)
          .onClick(() => {
            this.keyword = ''
            this.hasSearched = false
            this.books = []
          })
        Button('搜索').height(44).onClick(() => { this.doSearch() })
        Button('取消').height(44).fontColor(Color.Gray).backgroundColor(Color.White)
          .onClick(() => { this.router.back() })
      }.width('100%').padding(10)

      if (!this.hasSearched) {
        Text('输入书名或作者名称进行搜索').fontSize(14).fontColor(Color.Gray).margin({ top: 40 })
      }

      if (this.hasSearched && this.books.length === 0) {
        Text('未找到相关书籍').fontSize(14).fontColor(Color.Gray).margin({ top: 40 })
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
    }.width('100%').height('100%')
  }
}
