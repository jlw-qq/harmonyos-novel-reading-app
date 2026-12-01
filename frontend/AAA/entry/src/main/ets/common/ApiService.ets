import { http } from '@kit.NetworkKit'
import { BookInfo } from '../model/BookInfo'
import { Category } from '../model/Category'
import { Chapter } from '../model/Chapter'
import { Announcement } from '../model/Announcement'

const BASE_URL: string = 'http://10.0.2.2:8080'
// const BASE_URL: string = 'http://localhost:8080'
let tokenStr: string = ''

export function setToken(token: string): void {
  tokenStr = token
}

class PageData {
  records: Array<BookInfo> = []
  total: number = 0
  current: number = 0
}

function doGet(url: string, params?: Record<string, string>): Promise<string> {
  return new Promise((resolve: (value: string) => void, reject: (reason: string) => void) => {
    let httpRequest = http.createHttp()
    let options: http.HttpRequestOptions = {}
    options.method = http.RequestMethod.GET
    if (params != undefined) {
      let keys: Array<string> = Object.keys(params)
      let parts: Array<string> = []
      for (let i: number = 0; i < keys.length; i++) {
        parts.push(keys[i] + '=' + encodeURIComponent(params[keys[i]]))
      }
      url = url + '?' + parts.join('&')
    }
    httpRequest.request(url, options).then((resp) => {
      httpRequest.destroy()
      if (resp.responseCode == 200) {
        resolve(resp.result.toString())
      } else {
        reject('网络请求失败: ' + resp.responseCode.toString())
      }
    }).catch(() => {
      httpRequest.destroy()
      reject('网络连接失败')
    })
  })
}

function doPost(url: string, body: string): Promise<string> {
  return new Promise((resolve: (value: string) => void, reject: (reason: string) => void) => {
    let httpRequest = http.createHttp()
    let h: Record<string, string> = {}
    h['Content-Type'] = 'application/json'
    let options: http.HttpRequestOptions = {}
    options.method = http.RequestMethod.POST
    options.header = h
    options.extraData = body
    httpRequest.request(url, options).then((resp) => {
      httpRequest.destroy()
      if (resp.responseCode == 200) {
        resolve(resp.result.toString())
      } else {
        reject('网络请求失败: ' + resp.responseCode.toString())
      }
    }).catch(() => {
      httpRequest.destroy()
      reject('网络连接失败')
    })
  })
}

function doDelete(url: string, params: Record<string, string>): Promise<string> {
  let keys: Array<string> = Object.keys(params)
  let queryParts: Array<string> = []
  for (let i = 0; i < keys.length; i++) {
    queryParts.push(keys[i] + '=' + params[keys[i]])
  }
  let fullUrl = url + '?' + queryParts.join('&')
  return new Promise((resolve: (value: string) => void, reject: (reason: string) => void) => {
    let httpRequest = http.createHttp()
    let options: http.HttpRequestOptions = {}
    options.method = http.RequestMethod.DELETE
    httpRequest.request(fullUrl, options).then((resp) => {
      httpRequest.destroy()
      if (resp.responseCode == 200) {
        resolve(resp.result.toString())
      } else {
        reject('网络请求失败: ' + resp.responseCode.toString())
      }
    }).catch(() => {
      httpRequest.destroy()
      reject('网络连接失败')
    })
  })
}

function doPut(url: string): Promise<string> {
  return new Promise((resolve: (value: string) => void, reject: (reason: string) => void) => {
    let httpRequest = http.createHttp()
    let options: http.HttpRequestOptions = { method: http.RequestMethod.PUT }
    httpRequest.request(url, options).then((resp) => {
      httpRequest.destroy()
      if (resp.responseCode == 200) {
        resolve(resp.result.toString())
      } else {
        reject('网络请求失败: ' + resp.responseCode.toString())
      }
    }).catch(() => {
      httpRequest.destroy()
      reject('网络连接失败')
    })
  })
}

function doPutJson(url: string, body: string): Promise<string> {
  return new Promise((resolve: (value: string) => void, reject: (reason: string) => void) => {
    let httpRequest = http.createHttp()
    let h: Record<string, string> = {}
    h['Content-Type'] = 'application/json'
    let options: http.HttpRequestOptions = { method: http.RequestMethod.PUT, header: h, extraData: body }
    httpRequest.request(url, options).then((resp) => {
      httpRequest.destroy()
      if (resp.responseCode == 200) {
        resolve(resp.result.toString())
      } else {
        reject('网络请求失败: ' + resp.responseCode.toString())
      }
    }).catch(() => {
      httpRequest.destroy()
      reject('网络连接失败')
    })
  })
}

function fixCoverUrl(data: Record<string, Object>): void {
  let cover = data['coverUrl']
  if (cover != undefined && typeof cover === 'string') {
    let url: string = cover as string
    if (url.startsWith('http') == false) {
      data['coverUrl'] = BASE_URL + url
    }
  }
}

function fixCoverUrlInArray(arr: Array<Object>): void {
  for (let i = 0; i < arr.length; i++) {
    fixCoverUrl(arr[i] as Record<string, Object>)
  }
}

function toBookInfo(data: Record<string, Object>): BookInfo {
  let book = new BookInfo()
  book.id = data['id'] as number
  book.title = data['title'] as string
  book.author = data['author'] as string
  book.coverUrl = data['coverUrl'] as string
  book.description = data['description'] as string
  book.categoryId = data['categoryId'] as number
  book.status = data['status'] as number
  book.wordCount = data['wordCount'] as number
  book.viewCount = (data['viewCount'] as number) || 0
  book.createTime = data['createTime'] as string
  book.updateTime = data['updateTime'] as string
  return book
}

function toBookInfoArray(arr: Array<Object>): Array<BookInfo> {
  let result: Array<BookInfo> = []
  for (let i = 0; i < arr.length; i++) {
    result.push(toBookInfo(arr[i] as Record<string, Object>))
  }
  return result
}

function toCategory(data: Record<string, Object>): Category {
  let cat = new Category()
  cat.id = data['id'] as number
  cat.name = data['name'] as string
  cat.sortOrder = data['sortOrder'] as number
  return cat
}

function toCategoryArray(arr: Array<Object>): Array<Category> {
  let result: Array<Category> = []
  for (let i = 0; i < arr.length; i++) {
    result.push(toCategory(arr[i] as Record<string, Object>))
  }
  return result
}

function toChapter(data: Record<string, Object>): Chapter {
  let ch = new Chapter()
  ch.id = data['id'] as number
  ch.bookId = data['bookId'] as number
  ch.chapterNo = data['chapterNo'] as number
  ch.title = data['title'] as string
  ch.content = data['content'] as string
  ch.wordCount = data['wordCount'] as number
  ch.isFree = data['isFree'] as number
  return ch
}

function toChapterArray(arr: Array<Object>): Array<Chapter> {
  let result: Array<Chapter> = []
  for (let i = 0; i < arr.length; i++) {
    result.push(toChapter(arr[i] as Record<string, Object>))
  }
  return result
}

function toAnnouncement(data: Record<string, Object>): Announcement {
  let a = new Announcement()
  a.id = data['id'] as number
  a.title = data['title'] as string
  a.content = data['content'] as string
  a.isTop = data['isTop'] as number
  a.status = data['status'] as number
  a.createTime = data['createTime'] as string
  a.updateTime = data['updateTime'] as string
  return a
}

function toAnnouncementArray(arr: Array<Object>): Array<Announcement> {
  let result: Array<Announcement> = []
  for (let i = 0; i < arr.length; i++) {
    result.push(toAnnouncement(arr[i] as Record<string, Object>))
  }
  return result
}

class ApiService {
  login(username: string, password: string): Promise<string> {
    let obj: Record<string, Object> = {}
    obj['username'] = username
    obj['password'] = password
    return doPost(BASE_URL + '/user/login', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      return parsed['data'] as string
    })
  }

  register(username: string, password: string, nickname: string): Promise<boolean> {
    let obj: Record<string, Object> = {}
    obj['username'] = username
    obj['password'] = password
    obj['nickname'] = nickname
    return doPost(BASE_URL + '/user/register', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  getUserInfo(): Promise<Object> {
    return new Promise((resolve: (value: Object) => void, reject: (reason: string) => void) => {
      let httpRequest = http.createHttp()
      let h: Record<string, string> = {}
      if (tokenStr.length > 0) {
        h['token'] = tokenStr
      }
      let options: http.HttpRequestOptions = { method: http.RequestMethod.GET, header: h }
      httpRequest.request(BASE_URL + '/user/info', options).then((resp) => {
        httpRequest.destroy()
        if (resp.responseCode == 200) {
          let parsed: Record<string, Object> = JSON.parse(resp.result.toString()) as Record<string, Object>
          resolve(parsed['data'] as Object)
        } else {
          reject('获取用户信息失败')
        }
      }).catch(() => {
        httpRequest.destroy()
        reject('网络连接失败')
      })
    })
  }

  updateUserInfo(data: Record<string, Object>): Promise<boolean> {
    return doPutJson(BASE_URL + '/user/update', JSON.stringify(data)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  getBookList(pageNum: number, categoryId?: number): Promise<PageData> {
    let params: Record<string, string> = {}
    params['pageNum'] = pageNum.toString()
    params['pageSize'] = '10'
    if (categoryId != undefined && categoryId > 0) {
      params['categoryId'] = categoryId.toString()
    }
    return doGet(BASE_URL + '/book/page', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data: Record<string, Object> = parsed['data'] as Record<string, Object>
      let records = data['records'] as Array<Object>
      fixCoverUrlInArray(records)
      let result = new PageData()
      result.records = toBookInfoArray(records)
      result.total = data['total'] as number
      result.current = data['current'] as number
      return result
    })
  }

  getBookRank(pageNum: number, categoryId?: number): Promise<PageData> {
    let params: Record<string, string> = {}
    params['pageNum'] = pageNum.toString()
    params['pageSize'] = '10'
    if (categoryId != undefined && categoryId > 0) {
      params['categoryId'] = categoryId.toString()
    }
    return doGet(BASE_URL + '/book/rank', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data: Record<string, Object> = parsed['data'] as Record<string, Object>
      let records = data['records'] as Array<Object>
      fixCoverUrlInArray(records)
      let result = new PageData()
      result.records = toBookInfoArray(records)
      result.total = data['total'] as number
      result.current = data['current'] as number
      return result
    })
  }

  getBookDetail(bookId: number): Promise<BookInfo> {
    return doGet(BASE_URL + '/book/' + bookId.toString()).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data: Record<string, Object> = parsed['data'] as Record<string, Object>
      fixCoverUrl(data)
      return toBookInfo(data)
    })
  }

  bookView(bookId: number): Promise<string> {
    return doPut(BASE_URL + '/book/view/' + bookId.toString())
  }

  searchBooks(keyword: string): Promise<Array<BookInfo>> {
    let params: Record<string, string> = {}
    params['keyword'] = keyword
    return doGet(BASE_URL + '/book/search', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Array<Object>
      fixCoverUrlInArray(data)
      return toBookInfoArray(data)
    })
  }

  getCategoryList(): Promise<Array<Category>> {
    return doGet(BASE_URL + '/category/list').then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Array<Object>
      return toCategoryArray(data)
    })
  }

  addToBookshelf(userId: number, bookId: number): Promise<boolean> {
    let obj: Record<string, Object> = {}
    obj['userId'] = userId
    obj['bookId'] = bookId
    return doPost(BASE_URL + '/bookshelf/add', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  updateBookshelfStatus(userId: number, bookId: number, status: number): Promise<boolean> {
    return new Promise((resolve: (value: boolean) => void, reject: (reason: string) => void) => {
      let httpRequest = http.createHttp()
      let options: http.HttpRequestOptions = { method: http.RequestMethod.POST }
      let url = BASE_URL + '/bookshelf/updateStatus?userId=' + userId.toString() + '&bookId=' + bookId.toString() + '&status=' + status.toString()
      httpRequest.request(url, options).then((resp) => {
        httpRequest.destroy()
        if (resp.responseCode == 200) {
          let parsed: Record<string, Object> = JSON.parse(resp.result.toString()) as Record<string, Object>
          let code: number = parsed['code'] as number
          resolve(code == 200)
        } else {
          reject('更新状态失败')
        }
      }).catch(() => {
        httpRequest.destroy()
        reject('网络连接失败')
      })
    })
  }

  getBookshelfList(userId: number): Promise<Array<Record<string, Object>>> {
    let params: Record<string, string> = {}
    params['userId'] = userId.toString()
    return doGet(BASE_URL + '/bookshelf/list', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Array<Object>
      fixCoverUrlInArray(data)
      let result: Array<Record<string, Object>> = []
      for (let i = 0; i < data.length; i++) {
        result.push(data[i] as Record<string, Object>)
      }
      return result
    })
  }

  getChapterList(bookId: number): Promise<Array<Chapter>> {
    let params: Record<string, string> = {}
    params['bookId'] = bookId.toString()
    return doGet(BASE_URL + '/chapter/list', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Array<Object>
      return toChapterArray(data)
    })
  }

  getChapterDetail(chapterId: number, bookId: number): Promise<Chapter> {
    let params: Record<string, string> = {}
    params['chapterId'] = chapterId.toString()
    params['bookId'] = bookId.toString()
    return doGet(BASE_URL + '/chapter/content', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data: Record<string, Object> = parsed['data'] as Record<string, Object>
      return toChapter(data)
    })
  }

  removeFromBookshelf(userId: number, bookId: number): Promise<boolean> {
    let params: Record<string, string> = {}
    params['userId'] = userId.toString()
    params['bookId'] = bookId.toString()
    return doDelete(BASE_URL + '/bookshelf/remove', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  saveReadingProgress(userId: number, bookId: number, chapterId: number, progressPercent: number, scrollPosition?: number): Promise<boolean> {
    let obj: Record<string, Object> = {}
    obj['userId'] = userId
    obj['bookId'] = bookId
    obj['chapterId'] = chapterId
    obj['progressPercent'] = progressPercent
    if (scrollPosition !== undefined) {
      obj['scrollPosition'] = scrollPosition
    }
    return doPost(BASE_URL + '/readingProgress/save', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  savePageProgress(userId: number, bookId: number, chapterId: number, pageNo: number, progressPercent: number): Promise<boolean> {
    let obj: Record<string, Object> = {}
    obj['userId'] = userId
    obj['bookId'] = bookId
    obj['chapterId'] = chapterId
    obj['pageNo'] = pageNo
    obj['progressPercent'] = progressPercent
    return doPost(BASE_URL + '/readingProgress/savePage', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  getReadingProgress(userId: number, bookId: number): Promise<Object> {
    let params: Record<string, string> = {}
    params['userId'] = userId.toString()
    params['bookId'] = bookId.toString()
    return doGet(BASE_URL + '/readingProgress/get', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      return parsed['data'] as Object
    })
  }

  getPageProgress(userId: number, bookId: number): Promise<Object> {
    let params: Record<string, string> = {}
    params['userId'] = userId.toString()
    params['bookId'] = bookId.toString()
    return doGet(BASE_URL + '/readingProgress/getPage', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      return parsed['data'] as Object
    })
  }

  getProgress(userId: number, bookId: number, mode: string): Promise<Object> {
    let params: Record<string, string> = {}
    params['userId'] = userId.toString()
    params['bookId'] = bookId.toString()
    params['mode'] = mode
    return doGet(BASE_URL + '/readingProgress/getProgress', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      return parsed['data'] as Object
    })
  }

  getReadStatus(userId: number, bookId: number): Promise<number> {
    let params: Record<string, string> = {}
    params['userId'] = userId.toString()
    params['bookId'] = bookId.toString()
    return doGet(BASE_URL + '/readingProgress/getReadStatus', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Record<string, Object>
      return data['readStatus'] as number
    })
  }

  startReading(userId: number, bookId: number, readStatus: number): Promise<boolean> {
    return new Promise<boolean>((resolve: (value: boolean) => void, reject: (reason: string) => void) => {
      let httpRequest = http.createHttp()
      let url = BASE_URL + '/readingProgress/startReading?userId=' + userId + '&bookId=' + bookId + '&readStatus=' + readStatus
      httpRequest.request(url, {
        method: http.RequestMethod.POST
      }, (err: Error | null, data: http.HttpResponse) => {
        httpRequest.destroy()
        if (err) {
          reject(err.message)
          return
        }
        let result: Record<string, Object> = JSON.parse(data.result as string) as Record<string, Object>
        resolve((result['code'] as number) === 200)
      })
    })
  }

  getAnnouncementList(): Promise<Array<Announcement>> {
    return doGet(BASE_URL + '/announcement/list').then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Array<Object>
      return toAnnouncementArray(data)
    })
  }

  adminGetBooks(pageNum: number, pageSize: number, keyword?: string): Promise<PageData> {
    let params: Record<string, string> = {}
    params['pageNum'] = pageNum.toString()
    params['pageSize'] = pageSize.toString()
    if (keyword != undefined && keyword.trim().length > 0) {
      params['keyword'] = keyword
    }
    return doGet(BASE_URL + '/admin/book/page', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data: Record<string, Object> = parsed['data'] as Record<string, Object>
      let records = data['records'] as Array<Object>
      fixCoverUrlInArray(records)
      let result = new PageData()
      result.records = toBookInfoArray(records)
      result.total = data['total'] as number
      result.current = data['current'] as number
      return result
    })
  }

  adminAddBook(book: Record<string, Object>): Promise<boolean> {
    return doPost(BASE_URL + '/admin/book/add', JSON.stringify(book)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminUpdateBook(book: Record<string, Object>): Promise<boolean> {
    return doPutJson(BASE_URL + '/admin/book/update', JSON.stringify(book)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminDeleteBook(id: number): Promise<boolean> {
    return doDelete(BASE_URL + '/admin/book/' + id.toString(), {}).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminGetUsers(pageNum: number, pageSize: number): Promise<Record<string, Object>> {
    let params: Record<string, string> = {}
    params['pageNum'] = pageNum.toString()
    params['pageSize'] = pageSize.toString()
    return doGet(BASE_URL + '/admin/user/page', params).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      return parsed['data'] as Record<string, Object>
    })
  }

  adminUpdateUserStatus(id: number, status: number): Promise<boolean> {
    let obj: Record<string, Object> = {}
    obj['id'] = id
    obj['status'] = status
    return doPutJson(BASE_URL + '/admin/user/status', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminDeleteUser(id: number): Promise<boolean> {
    return doDelete(BASE_URL + '/admin/user/' + id.toString(), {}).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminGetCategories(): Promise<Array<Category>> {
    return doGet(BASE_URL + '/admin/category/list').then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Array<Object>
      return toCategoryArray(data)
    })
  }

  adminAddCategory(name: string, sortOrder: number): Promise<boolean> {
    let obj: Record<string, Object> = {}
    obj['name'] = name
    obj['sortOrder'] = sortOrder
    return doPost(BASE_URL + '/admin/category/add', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminUpdateCategory(cat: Record<string, Object>): Promise<boolean> {
    return doPutJson(BASE_URL + '/admin/category/update', JSON.stringify(cat)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminDeleteCategory(id: number): Promise<boolean> {
    return doDelete(BASE_URL + '/admin/category/' + id.toString(), {}).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminGetAnnouncements(): Promise<Array<Announcement>> {
    return doGet(BASE_URL + '/announcement/admin/list').then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let data = parsed['data'] as Array<Object>
      return toAnnouncementArray(data)
    })
  }

  adminAddAnnouncement(data: Record<string, Object>): Promise<boolean> {
    return doPost(BASE_URL + '/announcement/admin/add', JSON.stringify(data)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminUpdateAnnouncement(data: Record<string, Object>): Promise<boolean> {
    return doPutJson(BASE_URL + '/announcement/admin/update', JSON.stringify(data)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminDeleteAnnouncement(id: number): Promise<boolean> {
    return doDelete(BASE_URL + '/announcement/admin/delete/' + id.toString(), {}).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      return code == 200
    })
  }

  adminLogin(username: string, password: string): Promise<Record<string, Object>> {
    let obj: Record<string, Object> = {}
    obj['username'] = username
    obj['password'] = password
    return doPost(BASE_URL + '/admin/login', JSON.stringify(obj)).then((raw: string) => {
      let parsed: Record<string, Object> = JSON.parse(raw) as Record<string, Object>
      let code: number = parsed['code'] as number
      if (code != 200) {
        throw new Error(parsed['msg'] as string || '登录失败')
      }
      return parsed['data'] as Record<string, Object>
    })
  }
}

let apiService: ApiService = new ApiService()
export default apiService as ApiService
