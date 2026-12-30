# richardyulong.github.io

个人主页源码，托管于 GitHub Pages。

- 访问地址：https://richardyulong.github.io
- 站点为单文件静态页：`index.html`（内联 CSS/JS，无外部依赖，无构建步骤）
- 主题：跟随系统浅色/暗色，右上角按钮可手动循环 `auto → light → dark`

## 本地修改流程

1. 直接编辑 `index.html`，浏览器双击即可预览。
2. 提交并推送到 `main` 分支，GitHub Pages 会在 1–2 分钟内自动重新发布。

```bash
git add .
git commit -m "更新首页内容"
git push origin main
```

## 需要替换的占位内容

- Hero 简介段落、项目列表里的描述
- 联系方式卡片里的邮箱 `hello@example.com`
- `index.html` 中 `<meta name="description">` 与 `<title>`

## 页面清单

| 路径 | 内容 |
|---|---|
| `/` | 站点首页（当前线上版，含 `#shows` 作品区） |
| `/demo/` | 星尘版主题预览（视频首屏 + 星尘粒子 + 玻璃卡片，`noindex`） |
| `/ideas/` | 待开发功能清单（本地草稿 + 导入导出，`noindex`） |
| `/data/ideas.json` | 待开发功能归档数据（公开、版本化） |
| `/data/projects.json` | 首页「在做的事」项目数据（GitHub 仓库快照） |
| `/assets/hero-loop.mp4` | 星云循环短片（H.264、无音轨、5 秒、16:9、720p）。首页背景已改为纯 CSS 星云 + Canvas 星尘，不再加载视频；此文件现由 `/demo/` 首屏使用 |
| `/assets/hero-poster.jpg` | 上述短片的封面图（`/demo/` 首屏视频层 poster） |

`/ideas/` 的数据流程：页面里新增/编辑 → 存在浏览器 localStorage → 点「导出 JSON」下载 → 交给维护者执行 `tools/push.ps1` 提交进仓库 → 全端可见。字段与规则见 `heweipage项目开发规范.md` 第 8.5 节。

## 发布通道（本机 github.com 被阻断）

本机 `github.com:443` 直连超时，`git push` / `git clone` 不可用；`api.github.com` 正常。因此：

```powershell
cd D:\hewei\heweipage
git add . && git commit -m "改动说明"      # 本地留痕
pwsh -File .\tools\push.ps1 -Message "改动说明"   # 通过 API 发布
pwsh -File .\tools\push.ps1 -Status               # 查看构建状态与线上可访问性
```

`tools/push.ps1` 会以「完整目录树替换」的方式同步：本地删掉的文件在远端也会被删除。
具备代理条件后，执行一次 `git fetch origin && git reset --hard origin/main` 对齐历史，即可回归标准 git 流程。

开发约束、配额限制、技术选型与数据接入方案见 **`heweipage项目开发规范.md`**。

## 注意

`.gh-token.txt` 是本地凭据文件，已在 `.gitignore` 中忽略，**不要提交**。
