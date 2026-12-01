# 书城应用后端接口文档

## 基本信息

- **Base URL**: `http://localhost:8080`
- **Content-Type**: `application/json`
- **统一响应格式**: `{ "code": 200, "data": ... }`（data 为实际负载）
- **鉴权方式**: Header `Authorization: Bearer <token>` 或 `token: <token>`

---

## 数据模型

### BookInfo（书籍信息）

```json
{
  "id": 1,
  "title": "三体",
  "author": "刘慈欣",
  "cover_url": "/covers/santi.jpg",
  "description": "...",
  "category_id": 4,
  "status": 1,
  "word_count": 900000,
  "view_count": 9999,
  "create_time": "2024-01-01 12:00:00",
  "update_time": "2024-06-01 12:00:00"
}
```

> `status` = 0 连载中 / 1 已完结

### Category（分类）

```json
{ "id": 1, "name": "科幻", "sort_order": 1 }
```

### BookshelfItem（书架条目）

```json
{
  "id": 1,
  "book_id": 1,
  "title": "三体",
  "author": "刘慈欣",
  "cover_url": "/covers/santi.jpg",
  "description": "...",
  "category_id": 4,
  "word_count": 900000,
  "view_count": 9999,
  "status": 0,
  "update_time": "2026-07-15 10:00:00"
}
```

> `status` = 阅读状态：0 在读 / 1 想读 / 2 已读完

### Announcement（公告）

```json
{
  "id": 1,
  "title": "系统升级公告",
  "content": "书城系统将于...",
  "create_time": "2026-07-15 09:00:00"
}
```

### Chapter（章节）

```json
{
  "id": 1,
  "book_id": 1,
  "chapter_no": 1,
  "title": "第一章 陨落的天才",
  "content": "正文内容...",
  "word_count": 3500,
  "is_free": 1
}
```

### PageResult（分页包装）

```json
{
  "records": [ ... ],
  "total": 50,
  "current": 1
}
```

### ReadingProgress（阅读进度）

```json
{
  "chapterId": 5,
  "scrollPosition": 1250,
  "progressPercent": 50
}
```

---

## 接口清单（共 18 个）

### 1. 用户登录

```
POST /user/login
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| username | string | 是 | 用户名 |
| password | string | 是 | 密码 |

**成功响应：** `{ "code": 200, "data": "eyJhbGciOiJIUzI1NiIs..." }`（data = token 字符串）

**调用方：** LoginPage

---

### 2. 用户注册

```
POST /user/register
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| username | string | 是 | 用户名（唯一） |
| password | string | 是 | 密码 |
| nickname | string | 否 | 昵称 |

**成功响应：** `{ "code": 200 }`

**调用方：** RegisterPage

---

### 3. 获取用户信息（需鉴权）

```
GET /user/info
```

无参数。从 token 识别用户。

**成功响应：** `{ "code": 200, "data": { "id": 1, "username": "...", "nickname": "...", "avatar": "..." } }`

**调用方：** LoginPage（登录后调用）

---

### 4. 获取书籍列表

```
GET /book/page
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| pageNum | string | 是 | 页码 |
| pageSize | string | 是 | 每页条数，固定 "10" |
| categoryId | string | 否 | 分类 ID |

**成功响应：** `{ "code": 200, "data": { "records": [...], "total": 50, "current": 1 } }`

**调用方：** ProductHome, CategoryPage

---

### 5. 获取书籍详情

```
GET /book/{id}
```

**成功响应：** `{ "code": 200, "data": { ...BookInfo } }`

**调用方：** BookDetailPage

---

### 6. 搜索书籍

```
GET /book/search
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| keyword | string | 是 | 关键词 |
| pageNum | string | 是 | 页码 |
| pageSize | string | 是 | 每页条数，固定 "10" |

**成功响应：** `{ "code": 200, "data": { "records": [...], "total": ... } }`

**调用方：** SearchPage

---

### 7. 增加阅读量（需鉴权）

```
POST /book/view
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| book_id | number | 是 | 书籍 ID |

**成功响应：** `{ "code": 200 }`

**调用方：** BookDetailPage

---

### 8. 获取分类列表

```
GET /category/list
```

无参数。

**成功响应：** `{ "code": 200, "data": [ ...Category ] }`

**调用方：** ProductHome, CategoryPage

---

### 9. 检查书籍是否在书架（需鉴权）

```
GET /bookshelf/check
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| userId | string | 是 | 用户 ID |
| bookId | string | 是 | 书籍 ID |

**成功响应：** `{ "code": 200, "data": true }`（data = boolean）

**调用方：** BookDetailPage

---

### 10. 加入书架（需鉴权）

```
POST /bookshelf/add
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| user_id | number | 是 | 用户 ID |
| book_id | number | 是 | 书籍 ID |

**成功响应：** `{ "code": 200 }`

**调用方：** BookDetailPage

---

### 11. 更新阅读状态（需鉴权）

```
POST /bookshelf/updateStatus
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| user_id | number | 是 | 用户 ID |
| book_id | number | 是 | 书籍 ID |
| status | number | 是 | 0=在读, 1=想读, 2=已读完 |

**成功响应：** `{ "code": 200 }`

**调用方：** Book

---

### 12. 获取书架列表（需鉴权）

```
GET /bookshelf/list
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| userId | string | 是 | 用户 ID |

**成功响应：** `{ "code": 200, "data": [ ...BookshelfItem ] }`

**调用方：** Book

---

### 13. 移除书架（需鉴权）

```
DELETE /bookshelf/remove
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| userId | string | 是 | 用户 ID |
| bookId | string | 是 | 书籍 ID |

**成功响应：** `{ "code": 200 }`

**调用方：** Book

---

### 14. 获取公告列表

```
GET /announcement/list
```

无参数。

**成功响应：** `{ "code": 200, "data": [ ...Announcement ] }`

**调用方：** My

---

### 15. 获取章节列表

```
GET /chapter/list
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| bookId | string | 是 | 书籍 ID |

**成功响应：** `{ "code": 200, "data": [ ...Chapter ] }`（不含 content）

**调用方：** ReaderPage

---

### 16. 获取章节内容

```
GET /chapter/content
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| chapterId | string | 是 | 章节 ID |
| bookId | string | 是 | 书籍 ID |

**成功响应：** `{ "code": 200, "data": { ...Chapter } }`（含 content）

**调用方：** ReaderPage

---

### 17. 保存阅读进度（需鉴权）

```
POST /readingProgress/save
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| user_id | number | 是 | 用户 ID |
| book_id | number | 是 | 书籍 ID |
| chapter_id | number | 是 | 当前章节 ID |
| progress_percent | number | 是 | 已完成百分比（0-100） |

**成功响应：** `{ "code": 200 }`

**调用方：** ReaderPage

---

### 18. 获取阅读进度（需鉴权）

```
GET /readingProgress/get
```

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| userId | string | 是 | 用户 ID |
| bookId | string | 是 | 书籍 ID |

**成功响应（有记录）：** `{ "code": 200, "data": { "chapterId": 5, "scrollPosition": 1250, "progressPercent": 50 } }`

**成功响应（无记录）：** `{ "code": 200, "data": { "chapterId": 0, "scrollPosition": 0, "progressPercent": 0 } }`

**调用方：** ReaderPage

---

## 总览

| # | 方法 | 路径 | 鉴权 | 调用方 | 前端状态 |
|---|------|------|------|--------|---------|
| 1 | POST | `/user/login` | 否 | LoginPage | ✅ 已实现 |
| 2 | POST | `/user/register` | 否 | RegisterPage | ✅ 已实现 |
| 3 | GET | `/user/info` | 是 | LoginPage | ✅ 已实现 |
| 4 | GET | `/book/page` | 否 | ProductHome, CategoryPage | ✅ 已实现 |
| 5 | GET | `/book/{id}` | 否 | BookDetailPage | ✅ 已实现 |
| 6 | GET | `/book/search` | 否 | SearchPage | ✅ 已实现 |
| 7 | POST | `/book/view` | 是 | BookDetailPage | ✅ 已实现 |
| 8 | GET | `/category/list` | 否 | ProductHome, CategoryPage | ✅ 已实现 |
| 9 | GET | `/bookshelf/check` | 是 | BookDetailPage | ✅ 已实现 |
| 10 | POST | `/bookshelf/add` | 是 | BookDetailPage | ✅ 已实现 |
| 11 | POST | `/bookshelf/updateStatus` | 是 | Book | ✅ 已实现 |
| 12 | GET | `/bookshelf/list` | 是 | Book | ✅ 已实现 |
| 13 | DELETE | `/bookshelf/remove` | 是 | Book | ✅ 已实现 |
| 14 | GET | `/announcement/list` | 否 | My | ✅ 已实现 |
| 15 | GET | `/chapter/list` | 否 | ReaderPage | ✅ 已实现 |
| 16 | GET | `/chapter/content` | 否 | ReaderPage | ✅ 已实现 |
| 17 | POST | `/readingProgress/save` | 是 | ReaderPage | ✅ 已实现 |
| 18 | GET | `/readingProgress/get` | 是 | ReaderPage | ✅ 已实现 |
