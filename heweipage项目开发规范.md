# heweipage 项目开发规范

> 版本：v1.0　最后更新：2026-12-30
> 适用范围：`D:\hewei\heweipage` 本地工作区，及部署在 GitHub Pages 上的 `richardyunlong.github.io` 站点

---

## 1. 文档目的

本规范把「GitHub Pages 能做什么、不能做什么」固化为项目约束，避免后续开发中选了 Pages 承载不了的技术方案，把返工挡在设计阶段。

**一句话原则**：只要功能里出现下面四件事之一 —— **服务器要保存状态、要校验权限、要持有密钥、要定时跑** —— GitHub Pages 就不合格，必须往上叠一层 Serverless（Cloudflare Workers / Vercel Functions）或换成 VPS。纯展示、纯读、纯前端计算，Pages 免费且够用。

---

## 2. 站点基本信息

| 项 | 值 |
|---|---|
| GitHub 账号 | `RichardYunlong` |
| 仓库 | `RichardYunlong/RichardYunlong.github.io`（Public） |
| 默认分支 | `main` |
| 线上地址 | https://richardyunlong.github.io |
| 托管方式 | GitHub Pages，Deploy from a branch，根目录 `/` |
| HTTPS | 已强制（Enforce HTTPS） |
| 本地工作区 | `D:\hewei\heweipage` |
| 本地凭据 | `.gh-token.txt`（已加入 `.gitignore`，禁止提交、禁止回显） |

**命名规则**：用户站点仓库名必须与账号名**大小写完全一致**（`RichardYunlong.github.io`）。写成全小写 `richardyulong.github.io` 会被 GitHub 判定为项目站点，地址变成 `/richardyulong.github.io/` 子路径 —— 本项目已踩过这个坑。

### 2.1 作者名与文案规则（强制）

- `hewei` 在本项目是**专有名词**，作为网站作者姓名使用时，**一律写作 `HeWei`，不译为中文**。除非明确要求中文表述，任何页面、文档、提交说明、图标文字中都不得出现其汉字形式。
- 站点署名统一为 `HeWei · Richard`。
- 缩写标识（品牌标记、favicon）使用大写首字母 `H`，不使用汉字。

---

## 3. 架构层约束（硬限制，无法绕过）

GitHub Pages 本质是「一个 Git 仓库 + 全球 CDN 静态分发」：它只把仓库里的文件原样发出去，**不执行任何程序**。

| 做不到的事 | 后果 / 应对 |
|---|---|
| 运行 PHP / Python / Node / Java 等任何服务端程序 | 无后端，所有逻辑只能在浏览器里跑 |
| 连接数据库（MySQL / Postgres / SQLite） | 没有进程能持有连接 → 见第 6 节 |
| 写文件、上传保存 | 文件系统只读，每次部署覆盖 |
| 定时任务 / 后台常驻进程 | 没有进程生命周期 |
| 安全存放密钥 | 前端代码全网可读，任何 secret 都等于泄露 |
| 访问控制（登录后才可看） | 站点对全网公开，仓库设为私有也一样 |
| 发邮件、处理支付、服务端校验 | 无服务端能力 |

官方明确：Pages 是静态托管服务，不支持 PHP、Ruby、Python 这类服务端代码。

---

## 4. 配额与限制

| 限制项 | 数值 | 性质 |
|---|---|---|
| 已发布站点体积 | **最大 1 GB** | 硬上限 |
| 源仓库体积 | 建议 ≤ 1 GB | 软建议 |
| 单个文件 | GitHub 拦截 > 100 MiB | 硬 |
| 月带宽 | 100 GB/月 | 软限制（超限可能限流或收到建议加 CDN 的邮件） |
| 构建次数 | 10 次/小时（分支发布模式） | 软限制（改用自定义 Actions 工作流不受此限） |
| 部署耗时 | > 10 分钟超时 | 硬 |
| 每账号用户站点 | 1 个 | 结构性 |

**条款限制**：Pages 不允许用作免费主机来跑电商、商业交易站或 SaaS 主站，也不可用于处理密码、信用卡等敏感信息。个人主页、作品集、博客、文档站属于合规用途。

### 4.1 体积瓶颈的真实排序

源码文本几乎不占体积（1 MB HTML ≈ 两三万行代码），行数从来不是问题。真正的瓶颈按优先级：

1. **单文件过大** —— 视频、模型、大图（一个 200 MB 视频直接顶到上限）
2. **图片总量** —— 数百张未压缩高清图比代码重得多
3. **构建时长 > 10 分钟** —— 产物太大或构建链太重
4. **构建频率 > 10 次/小时** —— 高频 CI 提交才会触发

### 4.2 项目工程阈值（内部约定）

| 指标 | 阈值 |
|---|---|
| 仓库总体积 | < 300 MB |
| 发布产物体积 | < 500 MB |
| 单文件体积 | < 20 MB |
| 单次构建耗时 | < 3 分钟 |

超出任一阈值时，必须先把资源外置（对象存储 + CDN）再继续开发。

---

## 5. 技术选型规范

浏览器只认 HTML / CSS / JavaScript。

### 5.1 允许

任何最终**编译成静态文件**的技术栈：TypeScript、SCSS、Vue、React、Svelte、Astro、Hugo、VitePress、Eleventy 等。框架只是构建工具，产物仍是 `.html/.css/.js`。

### 5.2 禁止

任何需要运行时解释执行的服务端技术：Django、Flask、Express、Laravel、Spring、WordPress(PHP) 等。

### 5.3 按用途推荐

| 需求 | 推荐栈 | 理由 |
|---|---|---|
| 个人主页 / 作品集 | 纯手写单文件 HTML，或 Astro | 零构建、零依赖，当前站点即此路线 |
| 技术文档 / 博客 | VitePress 或 Hugo | 内容用 Markdown 写，产物小，SEO 友好 |
| 有交互的应用（表单、看板、编辑器） | Vite + React/Vue | 注意 SPA 刷新子路由 404，需配 404 回退或改静态路由 |
| 类 App 体验 | 上述 SPA + PWA | 无服务端也能装到桌面 |

### 5.4 当前站点形态

单文件静态站 `index.html`：内联 CSS/JS、无外部依赖、无构建步骤；跟随系统浅色/暗色，右上角按钮循环 `auto → light → dark`；响应式布局 + 入场动画。只有当内容规模明显变大（多篇文章、多页面）时才引入构建工具。

### 5.5 视觉资产与站点图标

站点标志为 CD 字形图案，经金属渐变处理（哑光金属质感，字母带高点光、背景保留原品牌蓝 `#2D9CE0`），版本已由维护者确认，**不得随意替换或重新调色**。

| 文件 | 尺寸 | 用途 |
|---|---|---|
| `assets/icon-32.png` | 32×32 | 浏览器 favicon |
| `assets/icon-180.png` | 180×180 | iOS 添加到主屏 |
| `assets/icon-192.png` | 192×192 | Android / PWA |
| `assets/icon-512.png` | 512×512 | 高清与分享 |
| `site.webmanifest` | — | 站点名 `HeWei Richard`、主题色 `#2D9CE0` |

**接入规则**

- 所有页面统一通过 `/assets/icon-*.png` 引用，禁止再使用内联 SVG data-uri 图标
- 新增页面时必须复制同一组 `<link rel="icon">`、`apple-touch-icon`、`manifest` 与 `theme-color`
- 更换图标时四个尺寸与 manifest 需同步替换，否则会出现“浏览器图标已变、主屏图标未变”的不一致
- favicon 存在强缓存，验收时用强制刷新（`Ctrl + F5`）或新开标签页，普通刷新的结果不可信
- 左上角品牌标记当前仍为字母 `H`，与图标并存属既定设计，改动需先确认

---

## 6. 数据与外部服务接入规范

Pages 本身不持有任何状态，但**前端可以直连别人的后端**。三条正路：

### 6.1 关系数据库 → BaaS

| 方案 | 能力 | 说明 |
|---|---|---|
| **Supabase** | Postgres + Auth + Storage + 实时订阅 | 最接近完整后端，用 RLS 行级权限，前端持 anon key 安全访问 |
| **Cloudflare D1 + Workers** | SQLite + 边缘函数 | Worker 当后端，D1 存数据，同域部署最省心 |
| **Turso** | SQLite 边缘复制 | 读多写少场景便宜 |
| **Neon / PlanetScale** | 托管 Postgres / MySQL | 需配 API 网关，不能前端直连 |
| **PocketBase** | 单文件 Go 后端（SQLite + Auth + 文件） | 需自备机器/VPS |

**密钥红线**：前端直连只允许使用 anon key + RLS 策略；service key 之类的高权限密钥只能出现在 Worker / 云函数中。

### 6.2 文件与附件 → 对象存储

禁止把大文件塞进 Git 仓库：Git 历史不可压缩（删文件后历史仍在，仓库永久臃肿），且单文件 100 MiB 硬拦。

| 方案 | 特点 |
|---|---|
| **Cloudflare R2** | 免费 10 GB 存储，出流量不计费，最划算 |
| 阿里云 OSS / 腾讯云 COS / 七牛 | 国内访问快，需备案域名 |
| AWS S3 | 海外场景 |

统一走**前端直传 + 预签名 URL**：浏览器拿一次性上传地址直接传给对象存储，不经过服务端，也不暴露密钥。

### 6.3 网盘（百度网盘 / 阿里云盘）→ 必须有中间层

硬约束：网盘开放平台 OAuth 需要 `client_secret`，只能放在服务端。前端直连等于密钥公开。

```
浏览器 → Worker / 云函数（持密钥、换 token、代理请求）→ 网盘 API
```

同时须知：网盘不适合当站点资源 CDN —— 直链会过期、有防盗链校验、接口有频控。它只适合「用户主动触发的文件操作」（存 / 取 / 列目录），不适合页面每次加载都去拉。

### 6.4 常见诉求的替代方案

| 诉求 | 方案 |
|---|---|
| 评论 | Giscus（用 GitHub Discussions 存储，零后端）、Utterances |
| 站内搜索 | Pagefind / Fuse.js / MiniSearch（纯前端本地索引） |
| 表单提交 | Formspree / Web3Forms，或自建 Worker |
| 用户登录 | Supabase Auth / Clerk / Auth0 |
| 访问统计 | Umami / Cloudflare Web Analytics（无 cookie） |

---

## 7. 方案选型决策

| 站点类型 | 选择 |
|---|---|
| 个人主页 / 作品集 / 文档 | **GitHub Pages（当前方案）**，静态展示、体量小、免费全球 CDN、自动 HTTPS |
| 需要增删改查的小应用（图鉴、资料库、档案） | **Cloudflare Pages + Workers + D1 + R2**；替代：Vercel + Supabase |
| 国内访问为主 | 阿里云 OSS / 腾讯云 COS 静态托管 + CDN + 备案域名（`*.github.io` 在国内部分网络下不稳定，属线路问题） |
| 需要常驻后端 + 本地数据目录的服务 | 不适用 Pages：**Cloudflare Tunnel** 映射本机服务，或租 VPS（Nginx 反代 + 数据目录外挂） |

---

## 8. 项目工作流

### 8.1 本地目录结构

```
D:\hewei\heweipage
├── index.html              # 站点首页（单文件，内联 CSS/JS）
├── README.md               # 项目说明
├── .gitignore              # 忽略凭据与本地文件
├── .nojekyll               # 关闭 Jekyll 处理
├── .gh-token.txt           # GitHub Token（禁止提交）
├── heweipage项目开发规范.md  # 本文档
├── data\
│   └── ideas.json          # 待开发功能归档数据（公开、版本化）
├── ideas\
│   └── index.html          # 待开发功能页（本地草稿 + 导入导出）
├── demo\
│   ├── index.html          # 星尘版主题预览页
│   └── assets\hero-poster.jpg
├── tools\
│   └── push.ps1            # 通过 GitHub API 推送（绕过被阻断的 github.com）
└── tests\
    └── push-check.txt      # 发布通道连通性测试文件
```

### 8.2 发布通道（重要）

本机 `github.com:443` 被阻断（TCP 直连超时），**`git push` 与 `git clone` 均不可用**；而 `api.github.com` 可正常访问。因此本项目采用双轨：

| 通道 | 用途 | 状态 |
|---|---|---|
| `git commit`（本地） | 版本留痕、回滚依据 | 正常 |
| `tools/push.ps1`（GitHub API） | 实际发布到远端 | 正常 |
| `git push` | 常规推送 | 需代理后才可用 |

脚本原理：读取本地文件 → 逐个建立 blob → 生成完整目录树（不带 base_tree，因此**能同步删除**）→ 创建 commit → 更新 `refs/heads/main`。

**已知差异**：本地 Git 提交历史与远端提交历史是两条链（内容一致、SHA 不同）。等具备代理条件后执行一次对齐，此后可回归标准 git 流程：

```bash
cd D:\hewei\heweipage
git fetch origin
git reset --hard origin/main
```

### 8.3 发布流程

```powershell
cd D:\hewei\heweipage
git add . && git commit -m "说明这次的改动"   # 本地留痕
pwsh -File .\tools\push.ps1                    # 推送到 GitHub
```

推送后 1–2 分钟由 Pages 自动重新构建发布，可用 `pwsh -File .\tools\push.ps1 -Status` 查看构建状态。

### 8.4 验收要求

- 每次发布后必须实测线上地址返回 200，并核对页面标题/关键文案是否正确
- 新增页面不得破坏已上线的页面与地址
- 凭据文件必须始终被 `.gitignore` 命中（`git check-ignore .gh-token.txt` 有输出）

### 8.5 待开发功能数据规范（`data/ideas.json`）



站点需要「记录灵感 → 逐个实现」的能力，但 Pages 无法在页面里写文件，因此采用**双层存储**：

| 层 | 载体 | 特性 |
|---|---|---|
| 即时层 | 浏览器 `localStorage`，键名 `heweipage.ideas.v1` | 新增/编辑立刻生效，离线可用；仅本机、清缓存即丢 |
| 归档层 | 仓库 `data/ideas.json` | 公开、版本化、跨设备可见；由 `tools/push.ps1` 提交 |

**写入流程**：页面记录 → 点「导出 JSON」下载 → 交由维护者提交进仓库 → Pages 重建 → 全端可见。

**数据结构**

```json
{
  "version": 1,
  "updated": "2026-12-30T00:00:00+08:00",
  "items": [
    {
      "id": "idea-20261230-001",
      "title": "卡片标题（必填，≤60 字）",
      "note": "说明（可空，≤600 字）",
      "status": "todo | doing | done",
      "priority": "high | mid | low",
      "createdAt": "2026-12-30",
      "doneAt": "2026-12-31"
    }
  ]
}
```

**字段规则**

- `id` 唯一，格式 `idea-YYYYMMDD-XXXX`，创建后不再变更
- `status` 三态流转：`todo → doing → done`，循环切换
- `priority` 仅三档，影响排序（high 先于 mid 先于 low）
- `doneAt` 仅在状态为 `done` 时写入
- 归档数据**对全网公开**：不得写入未公开作品名、合作方、私密计划等敏感内容
- 条目规模预期为几十至几百条，单文件体积远低于阈值，无需拆分

**界面约束**

- 页面路径 `/ideas/`，加 `noindex`，不参与搜索收录
- 本地草稿必须有可视提示（「本机新增 / 待归档」徽标 + 未归档条数横幅），避免误以为已同步
- 删除远端条目属于待提交改动，需导出后才在归档层生效

### 8.6 项目数据规范（`data/projects.json`）

首页「在做的事 · GitHub 项目」区块的数据源。字段取自 GitHub 仓库真实信息，简介优先用仓库 description，没有 description 时从该仓库 README 的首个标题/首段提炼（**不得凭项目名猜测内容**）。

```json
{
  "version": 1,
  "updated": "2026-12-30T00:00:00+08:00",
  "projects": [
    {
      "name": "仓库名",
      "desc": "一句话简介（≤60 字，来自 description 或 README）",
      "lang": "主语言",
      "stars": 0,
      "url": "https://github.com/RichardYunlong/仓库名"
    }
  ]
}
```

**规则**

- 新增或改名仓库后需同步刷新本文件，否则首页看不到
- `desc` 必须是可验证的描述，不写预期与宣传语
- 排序按维护者主观重要性，不按 star 或时间自动排
- 页面渲染失败时展示兜底提示，不允许空白区块
- 本文件是快照，不是实时接口（避免触发 GitHub API 每小时 60 次的限流）

---

## 9. 安全规范

1. `.gh-token.txt` 永不提交、永不在对话或日志中回显。
2. 当前 Token 为经典 Token，`repo` 权限覆盖账号下所有仓库。建议后续换成 Fine-grained Token，只授权 `RichardYunlong.github.io` 单个仓库，或定期 Revoke 重建。
3. 任何情况下不得把 service key、`client_secret` 写入前端代码。
4. 站点内容对全网公开，如需私密内容请改用带鉴权的托管方案。

---

## 10. 已知问题与待办

| 项 | 状态 |
|---|---|
| `github.com` 直连被阻断，git push 不可用 | 已知，用 `tools/push.ps1` 绕过 |
| 本地与远端 Git 历史分叉 | 已知，有代理后 `git reset --hard origin/main` 对齐 |
| 页面占位内容（邮箱 `hello@example.com`、简介、项目描述） | 待替换为真实内容 |
| 空仓库 `hewei`（无内容、未启用 Pages） | 可选清理，或留作项目型站点 |
| 自定义域名 | 未配置，如需 `hewei` 之类地址需自有域名 + CNAME |

---

## 11. 参考资料

- GitHub Pages limits：https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits
- About GitHub Pages：https://docs.github.com/en/pages/getting-started-with-github-pages/about-github-pages
- GitHub Docs：Pages 为静态托管服务，不支持服务端代码
- Cloudflare Pages / Workers / D1 / R2 文档
- Supabase 文档（Auth、RLS、Storage）
