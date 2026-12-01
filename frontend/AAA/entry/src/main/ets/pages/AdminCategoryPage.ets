import { promptAction } from '@kit.ArkUI'
import apiService from '../common/ApiService'
import { Category } from '../model/Category'

@Entry
@Component
struct AdminCategoryPage {
  @State categories: Array<Category> = []
  @State showForm: boolean = false
  @State editId: number = 0
  @State formName: string = ''
  @State formSortOrder: string = ''
  private router = this.getUIContext().getRouter()

  aboutToAppear() {
    this.loadCategories()
  }

  loadCategories() {
    apiService.adminGetCategories().then((data: Array<Category>) => {
      this.categories = data
    }).catch(() => {
      promptAction.showToast({ message: '加载失败' })
    })
  }

  openAddForm() {
    this.editId = 0
    this.formName = ''
    this.formSortOrder = ''
    this.showForm = true
  }

  openEditForm(cat: Category) {
    this.editId = cat.id
    this.formName = cat.name
    this.formSortOrder = cat.sortOrder.toString()
    this.showForm = true
  }

  saveCategory() {
    if (this.editId > 0) {
      let obj: Record<string, Object> = {}
      obj['id'] = this.editId
      obj['name'] = this.formName
      obj['sortOrder'] = parseInt(this.formSortOrder) || 0
      apiService.adminUpdateCategory(obj).then((ok: boolean) => {
        if (ok) {
          promptAction.showToast({ message: '更新成功' })
          this.showForm = false
          this.loadCategories()
        } else {
          promptAction.showToast({ message: '更新失败' })
        }
      })
    } else {
      apiService.adminAddCategory(this.formName, parseInt(this.formSortOrder) || 0).then((ok: boolean) => {
        if (ok) {
          promptAction.showToast({ message: '新增成功' })
          this.showForm = false
          this.loadCategories()
        } else {
          promptAction.showToast({ message: '新增失败' })
        }
      })
    }
  }

  deleteCategory(id: number) {
    promptAction.showDialog({
      title: '提示',
      message: '确定删除该分类吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#E53935' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        apiService.adminDeleteCategory(id).then((ok: boolean) => {
          if (ok) {
            promptAction.showToast({ message: '删除成功' })
            this.loadCategories()
          } else {
            promptAction.showToast({ message: '删除失败' })
          }
        })
      }
    })
  }

  build() {
    Column() {
      if (this.showForm) {
        Column({ space: 8 }) {
          Text(this.editId > 0 ? '编辑分类' : '新增分类').fontSize(20).fontWeight(FontWeight.Bold).margin({ bottom: 8 })
          TextInput({ placeholder: '分类名称', text: this.formName }).height(40).onChange((v) => { this.formName = v })
          TextInput({ placeholder: '排序序号', text: this.formSortOrder }).height(40).onChange((v) => { this.formSortOrder = v })
          Row({ space: 10 }) {
            Button('保存').backgroundColor(Color.Blue).onClick(() => { this.saveCategory() })
            Button('取消').backgroundColor(Color.Gray).onClick(() => { this.showForm = false })
          }.margin({ top: 8 })
        }.width('100%').padding(16)
      } else {
        Row({ space: 8 }) {
          Text('分类管理').fontSize(20).fontWeight(FontWeight.Bold).layoutWeight(1)
          Button('新增').backgroundColor(Color.Blue).onClick(() => { this.openAddForm() })
        }.width('100%').padding(16)

        Scroll() {
          Column({ space: 6 }) {
            ForEach(this.categories, (cat: Category) => {
              Column() {
                Text('ID: ' + cat.id.toString() + '  ' + cat.name)
                  .fontSize(15).fontWeight(FontWeight.Bold).width('100%')
                Text('排序: ' + cat.sortOrder.toString())
                  .fontSize(13).fontColor(Color.Gray).width('100%')
                Row({ space: 10 }) {
                  Button('编辑').height(32).fontSize(13).backgroundColor(Color.Blue)
                    .onClick(() => { this.openEditForm(cat) })
                  Button('删除').height(32).fontSize(13).backgroundColor(Color.Red)
                    .onClick(() => { this.deleteCategory(cat.id) })
                }.width('100%').justifyContent(FlexAlign.End)
              }.width('100%').padding(12).border({ width: 1, color: '#EEEEEE' }).borderRadius(6)
            })
          }.width('100%').padding({ left: 16, right: 16 })
        }.layoutWeight(1)
      }
    }.width('100%').height('100%').alignItems(HorizontalAlign.Center)
  }
}
