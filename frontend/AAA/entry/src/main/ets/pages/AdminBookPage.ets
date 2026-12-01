import { promptAction } from '@kit.ArkUI'
import apiService from '../common/ApiService'

@Entry
@Component
struct AdminBookPage {
  @State books: Array<Object> = []
  @State pageNum: number = 1
  @State total: number = 0
  @State keyword: string = ''
  @State showForm: boolean = false
  @State formId: number = 0
  @State formTitle: string = ''
  @State formAuthor: string = ''
  @State formCoverUrl: string = ''
  @State formDescription: string = ''
  @State formCategoryId: string = ''
  @State formStatus: string = '0'
  @State formWordCount: string = ''
  private router = this.getUIContext().getRouter()

  aboutToAppear() {
    this.loadBooks()
  }

  loadBooks() {
    let pageSize: number = 10
    apiService.adminGetBooks(this.pageNum, pageSize, this.keyword).then((data) => {
      this.books = data.records
      this.total = data.total
    }).catch(() => {
      promptAction.showToast({ message: '加载失败' })
    })
  }

  search() {
    this.pageNum = 1
    this.loadBooks()
  }

  openAddForm() {
    this.formId = 0
    this.formTitle = ''
    this.formAuthor = ''
    this.formCoverUrl = ''
    this.formDescription = ''
    this.formCategoryId = ''
    this.formStatus = '0'
    this.formWordCount = ''
    this.showForm = true
  }

  openEditForm(book: Object) {
    let b = book as Record<string, Object>
    this.formId = b['id'] as number
    this.formTitle = b['title'] as string
    this.formAuthor = b['author'] as string
    this.formCoverUrl = b['coverUrl'] as string
    this.formDescription = b['description'] as string
    this.formCategoryId = (b['categoryId'] as number).toString()
    this.formStatus = (b['status'] as number).toString()
    this.formWordCount = (b['wordCount'] as number).toString()
    this.showForm = true
  }

  saveBook() {
    let book: Record<string, Object> = {}
    if (this.formId > 0) {
      book['id'] = this.formId
    }
    book['title'] = this.formTitle
    book['author'] = this.formAuthor
    book['coverUrl'] = this.formCoverUrl
    book['description'] = this.formDescription
    book['categoryId'] = parseInt(this.formCategoryId) || 0
    book['status'] = parseInt(this.formStatus) || 0
    book['wordCount'] = parseInt(this.formWordCount) || 0

    let promise: Promise<boolean>
    if (this.formId > 0) {
      promise = apiService.adminUpdateBook(book)
    } else {
      promise = apiService.adminAddBook(book)
    }
    promise.then((ok: boolean) => {
      if (ok) {
        promptAction.showToast({ message: '保存成功' })
        this.showForm = false
        this.loadBooks()
      } else {
        promptAction.showToast({ message: '保存失败' })
      }
    }).catch(() => {
      promptAction.showToast({ message: '保存失败' })
    })
  }

  deleteBook(id: number) {
    promptAction.showDialog({
      title: '提示',
      message: '确定删除该书籍吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#E53935' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        apiService.adminDeleteBook(id).then((ok: boolean) => {
          if (ok) {
            promptAction.showToast({ message: '删除成功' })
            this.loadBooks()
          } else {
            promptAction.showToast({ message: '删除失败' })
          }
        })
      }
    })
  }

  getBf(book: Object, key: string): Object {
    return (book as Record<string, Object>)[key]
  }

  build() {
    Column() {
      if (this.showForm) {
        Column({ space: 8 }) {
          Text(this.formId > 0 ? '编辑书籍' : '新增书籍').fontSize(20).fontWeight(FontWeight.Bold).margin({ bottom: 8 })
          TextInput({ placeholder: '书名', text: this.formTitle }).height(40).onChange((v) => { this.formTitle = v })
          TextInput({ placeholder: '作者', text: this.formAuthor }).height(40).onChange((v) => { this.formAuthor = v })
          TextInput({ placeholder: '封面URL', text: this.formCoverUrl }).height(40).onChange((v) => { this.formCoverUrl = v })
          TextInput({ placeholder: '简介', text: this.formDescription }).height(60).onChange((v) => { this.formDescription = v })
          TextInput({ placeholder: '分类ID', text: this.formCategoryId }).height(40).onChange((v) => { this.formCategoryId = v })
          TextInput({ placeholder: '字数', text: this.formWordCount }).height(40).onChange((v) => { this.formWordCount = v })
          Row({ space: 12 }) {
            Text('状态：').fontSize(15)
            Button('连载中').height(36).fontSize(14)
              .backgroundColor(this.formStatus == '0' ? Color.Blue : Color.Gray)
              .onClick(() => { this.formStatus = '0' })
            Button('已完结').height(36).fontSize(14)
              .backgroundColor(this.formStatus == '1' ? Color.Blue : Color.Gray)
              .onClick(() => { this.formStatus = '1' })
          }.width('100%')
          Row({ space: 10 }) {
            Button('保存').backgroundColor(Color.Blue).onClick(() => { this.saveBook() })
            Button('取消').backgroundColor(Color.Gray).onClick(() => { this.showForm = false })
          }.margin({ top: 8 })
        }.width('100%').padding(16)
      } else {
        Row({ space: 8 }) {
          Stack() {
            TextInput({ placeholder: '搜索书名/作者', text: this.keyword }).height(40).width('100%')
              .onChange((v) => { this.keyword = v })
            if (this.keyword.length > 0) {
              Button('✕').height(36).width(36).fontSize(14).backgroundColor(Color.Gray)
                .position({ right: 4 }).onClick(() => { this.keyword = ''; this.search() })
            }
          }.height(40).layoutWeight(1)
          Button('搜索').height(40).onClick(() => { this.search() })
          Button('新增').height(40).backgroundColor(Color.Blue).onClick(() => { this.openAddForm() })
        }.width('100%').padding({ left: 16, right: 16, bottom: 8 })

        Scroll() {
          Column({ space: 6 }) {
            ForEach(this.books, (book: Object) => {
              Column() {
                Text((this.getBf(book, 'title') as string) + ' - ' + (this.getBf(book, 'author') as string))
                  .fontSize(15).fontWeight(FontWeight.Bold).width('100%')
                Text('字数: ' + (this.getBf(book, 'wordCount') as number).toString() + '  阅读: '
                  + (this.getBf(book, 'viewCount') as number).toString())
                  .fontSize(13).fontColor(Color.Gray).width('100%')
                Text('状态: ' + ((this.getBf(book, 'status') as number) == 1 ? '已完结' : '连载中'))
                  .fontSize(13).fontColor(Color.Gray).width('100%')
                Row({ space: 10 }) {
                  Button('编辑').height(32).fontSize(13).backgroundColor(Color.Blue)
                    .onClick(() => { this.openEditForm(book) })
                  Button('删除').height(32).fontSize(13).backgroundColor(Color.Red)
                    .onClick(() => { this.deleteBook(this.getBf(book, 'id') as number) })
                }.width('100%').justifyContent(FlexAlign.End)
              }.width('100%').padding(12).border({ width: 1, color: '#EEEEEE' }).borderRadius(6)
            })
          }.width('100%').padding({ left: 16, right: 16 })
        }.layoutWeight(1)

        Row({ space: 10 }) {
          Button('上一页').onClick(() => {
            if (this.pageNum > 1) { this.pageNum--; this.loadBooks() }
          })
          Text('第 ' + this.pageNum.toString() + ' 页')
          Button('下一页').onClick(() => {
            if (this.pageNum * 10 < this.total) { this.pageNum++; this.loadBooks() }
          })
        }.padding(16)
      }
    }.width('100%').height('100%').alignItems(HorizontalAlign.Center)
  }
}
