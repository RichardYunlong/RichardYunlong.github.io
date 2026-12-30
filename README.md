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

## 注意

`.gh-token.txt` 是本地凭据文件，已在 `.gitignore` 中忽略，**不要提交**。
