# 鸿蒙小说阅读 App

基于 HarmonyOS 的小说阅读应用，前端使用 ArkTS，后端为 Spring Boot 3 + MyBatis-Plus 的 REST 服务，支持书籍浏览、章节阅读、书架管理与阅读进度同步。

> 说明：本项目为团队课程项目（5 人），**本仓库作为作品集展示，后端由姜力文负责**；前端与测试由队友协作完成。

## 技术栈

| 层 | 技术 |
|---|---|
| 前端 | HarmonyOS ArkTS |
| 后端 | Java 17 / Spring Boot 3.1 / Maven |
| 持久层 | MyBatis-Plus 3.5（分页插件、条件构造器、代码生成器） |
| 数据库 | MySQL 8 |
| 缓存 | Redis（登录态存储与失效控制） |
| 安全 | JWT（jjwt 0.11.5）+ Spring Security + BCrypt |
| 文档 | Knife4j / OpenAPI3 |

## 后端模块

用户、书籍、分类、章节、书架、阅读进度、公告、管理端等 9 个 REST 模块。

## 关键设计

**登录态：JWT + Redis 双校验**

签发 token 的同时写入 Redis（`user:token:{userId}`）。请求进入 `JwtInterceptor` 后先校验签名，再比对 Redis 中的令牌，不一致即拒绝——因此支持**主动踢下线**与 token 失效控制。密码使用 BCrypt 加密存储。

**统一响应与异常**

`Result` / `ResultCode` 统一返回结构，`@RestControllerAdvice` 全局异常处理器兜底，避免异常信息直接暴露给前端。

## 本地运行

```bash
# 1. 建库并导入 MySQL（库名 novel_reader）
# 2. 启动 Redis（默认 127.0.0.1:6379）
# 3. 配置数据库与密钥（二选一）

# 方式 A：环境变量（推荐）
export DB_USERNAME=root
export DB_PASSWORD=你的密码
export JWT_SECRET=你的随机密钥

# 方式 B：直接修改 backend/novelApp/src/main/resources/application.yml

# 4. 启动后端
cd backend/novelApp
mvn spring-boot:run
```

- 服务地址：`http://localhost:8080`
- 接口文档：`http://localhost:8080/doc.html`
- 前端：用 DevEco Studio 打开 `frontend/` 目录

## 目录结构

```
harmonyos-novel-reading-app/
├── frontend/        # HarmonyOS ArkTS 客户端
├── backend/         # Spring Boot 服务
│   └── novelApp/
│       └── src/main/java/com/cafuc/novelapp/
│           ├── bean/         # 实体
│           ├── controller/   # 9 个 REST 控制器
│           ├── service/      # 业务层
│           ├── mapper/       # MyBatis-Plus Mapper
│           ├── config/       # 鉴权拦截、异常处理、Redis、Swagger
│           └── util/         # JWT、Redis 工具
└── 后端接口完整文档.md
```
