# File Paste

极速剪贴板图片与文件粘贴分享应用，基于 Calcit WASI HTTP、Unionid 数据库、腾讯云 COS v5 预签名直传与 Respo 前端构建。

在线浏览源码：<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=TopixIM/file-paste" target="_blank" rel="noopener noreferrer">Calcit Viewer</a>

## 功能概览

- **剪贴板即贴即传**：在页面中直接按 `Ctrl+V` / `Cmd+V` 粘贴截图，或拖拽/点击选择本地文件上传。
- **腾讯云 COS v5 预签名直传**：后端在纯 Static-Core Calcit 中完成 SHA-1 / HMAC-SHA1 与 COS v5 `q-sign-algorithm=sha1` 签名，浏览器直接 `PUT` 上传至 COS 对象存储。
- **文件画廊与一键复制**：支持图片缩略图预览、文件大小格式化、一键复制直链 / Markdown（`![name](url)`）、新窗口打开及删除记录。
- **多用户隔离与认证**：基于 Argon2id 密码哈希、AEAD HttpOnly Cookie 与邀请码注册（`APP_INVITE_CODE`），严格按 `owner_username` 隔离每位用户的文件列表。

## 目录结构

- `calcit.cirru`：Calcit Snapshot 源码，包含 `:http`（WASI HTTP 后端）与 `:web`（Respo 浏览器前端）两个入口。
- `db/`：Unionid 数据表结构（`schema.unid`）、迁移脚本（`migrations/0001_initial.unid`）与查询定义（`queries/*.unid`）。
- `index.html`、`client.mjs`、`public/`：Vite 前端入口、Material Design 3 样式与静态图标。
- `.github/workflows/upload.yaml`：CI 校验、Vite COS CDN 资源上传与 WASI 组件部署流水线。

## 本地开发与验证

```bash
# 安装并校验 Calcit / Node 依赖
caps --strict --ci --locked
yarn install --immutable

# 类型检查与测试
calcit calcit.cirru --entry http --check-only --all-defs --include-tests
calcit calcit.cirru --entry web --check-only --all-defs --include-tests
calcit calcit.cirru --entry http test app.wasi.cos --require-match
calcit calcit.cirru --entry http test app.wasi.config --require-match
calcit calcit.cirru --entry http test app.wasi.http --require-match

# 构建 WASI HTTP 组件与 Vite 前端产物
yarn build-wasi
yarn compile-page && yarn release-page
```

## 环境变量

- 认证与存储：`APP_ENV`、`UNIONID_AUTH_TOKEN`、`APP_JWT_SECRET`、`APP_SESSION_KEY`（或 `APP_COOKIE_KEY_HEX`）、`APP_INVITE_CODE`
- 腾讯云 COS（可选）：`COS_SECRET_ID`、`COS_SECRET_KEY`、`COS_BUCKET`、`COS_REGION`（默认 `ap-shanghai`）、`COS_PUBLIC_BASE_URL`（可选）、`COS_PREFIX`（默认 `file-paste/`）

## 限制

- 未配置腾讯云 COS 密钥时，`POST /api/uploads/presign` 返回 `503 cos_not_configured`，健康检查、认证与文件列表接口仍可正常使用。
- 删除接口仅移除数据库中的文件记录，不会自动删除 COS 桶内的远端对象。
