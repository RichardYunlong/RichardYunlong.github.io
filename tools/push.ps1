# push.ps1 — 通过 GitHub API 发布站点（绕过被阻断的 github.com:443）
# 用法：
#   pwsh -File .\tools\push.ps1 -Message "改动说明"     # 发布当前目录全部文件
#   pwsh -File .\tools\push.ps1 -Status                 # 查看 Pages 构建状态与线上可访问性
# 原理：读取本地文件 -> 建 blob -> 建完整目录树（不带 base_tree，因此同步删除）-> 建 commit -> 更新 refs/heads/main

[CmdletBinding()]
param(
  [string]$Message = "",
  [switch]$Status
)

$ErrorActionPreference = 'Stop'
$Repo       = 'RichardYunlong/RichardYunlong.github.io'
$Branch     = 'main'
$SiteUrl    = 'https://richardyunlong.github.io/'
$Root       = Split-Path -Parent $PSScriptRoot
$TokenFile  = Join-Path $Root '.gh-token.txt'
$Exclude    = @('.git', '.gh-token.txt', 'node_modules', '.DS_Store', 'Thumbs.db')

if (-not (Test-Path $TokenFile)) { throw "缺少凭据文件：$TokenFile" }
$Token = (Get-Content $TokenFile -Raw).Trim()
if ([string]::IsNullOrWhiteSpace($Token)) { throw "凭据文件为空：$TokenFile" }

$H = @{
  Authorization = "Bearer $Token"
  'User-Agent'  = 'heweipage-push'
  Accept        = 'application/vnd.github+json'
}
$Api = "https://api.github.com/repos/$Repo"

# ── 状态查询模式 ─────────────────────────────
if ($Status) {
  $pages = Invoke-RestMethod "$Api/pages" -Headers $H -TimeoutSec 25
  $build = Invoke-RestMethod "$Api/pages/builds/latest" -Headers $H -TimeoutSec 25
  "Pages 状态 : $($pages.status)"
  "最近构建   : $($build.status)  用时 $($build.duration)s  更新于 $($build.updated_at)"
  "站点地址   : $($pages.html_url)"
  try {
    $r = Invoke-WebRequest $SiteUrl -TimeoutSec 25
    $title = ([regex]::Match($r.Content, '<title>(.*?)</title>')).Groups[1].Value
    "线上检测   : HTTP $($r.StatusCode)  大小 $($r.Content.Length) 字节  标题「$title」"
  } catch {
    "线上检测   : 失败 — $($_.Exception.Message.Split([Environment]::NewLine)[0])"
  }
  return
}

# ── 收集待发布文件 ───────────────────────────
$files = Get-ChildItem -LiteralPath $Root -Recurse -File -Force |
  Where-Object {
    $rel = $_.FullName.Substring($Root.Length + 1)
    $parts = $rel -split '\\'
    -not ($parts | Where-Object { $Exclude -contains $_ })
  }

if ($files.Count -eq 0) { throw "没有可发布的文件" }
Write-Host "待发布文件 $($files.Count) 个"

# ── 建 blob ────────────────────────────────
$tree = @()
foreach ($f in $files) {
  $rel = $f.FullName.Substring($Root.Length + 1).Replace('\', '/')
  $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName))
  $body = @{ content = $b64; encoding = 'base64' } | ConvertTo-Json -Compress
  $blob = Invoke-RestMethod "$Api/git/blobs" -Method Post -Headers $H -Body $body -ContentType 'application/json' -TimeoutSec 60
  $tree += @{ path = $rel; mode = '100644'; type = 'blob'; sha = $blob.sha }
  Write-Host ("  blob {0}  {1:N0} B" -f $rel, $f.Length)
}

# ── 建目录树（不带 base_tree：远端将与本目录完全一致，支持删除） ──
$treeResp = Invoke-RestMethod "$Api/git/trees" -Method Post -Headers $H `
  -Body (@{ tree = $tree } | ConvertTo-Json -Depth 6 -Compress) -ContentType 'application/json' -TimeoutSec 60

# ── 当前 HEAD 作为父提交 ────────────────────
$parent = $null
try {
  $ref = Invoke-RestMethod "$Api/git/ref/heads/$Branch" -Headers $H -TimeoutSec 25
  $parent = $ref.object.sha
} catch { $parent = $null }

if ([string]::IsNullOrWhiteSpace($Message)) {
  $Message = "更新站点内容 {0:yyyy-MM-dd HH:mm}" -f (Get-Date)
}

$commitBody = @{ message = $Message; tree = $treeResp.sha }
if ($parent) { $commitBody.parents = @($parent) }
$commit = Invoke-RestMethod "$Api/git/commits" -Method Post -Headers $H `
  -Body ($commitBody | ConvertTo-Json -Depth 4 -Compress) -ContentType 'application/json' -TimeoutSec 60
Write-Host "提交已创建 $($commit.sha.Substring(0,7))"

# ── 更新分支引用 ────────────────────────────
if ($parent) {
  $null = Invoke-RestMethod "$Api/git/refs/heads/$Branch" -Method Patch -Headers $H `
    -Body (@{ sha = $commit.sha; force = $false } | ConvertTo-Json -Compress) -ContentType 'application/json' -TimeoutSec 60
} else {
  $null = Invoke-RestMethod "$Api/git/refs" -Method Post -Headers $H `
    -Body (@{ ref = "refs/heads/$Branch"; sha = $commit.sha } | ConvertTo-Json -Compress) -ContentType 'application/json' -TimeoutSec 60
}
Write-Host "已推送至 $Branch"

# ── 等待构建并验证 ──────────────────────────
Write-Host "等待 Pages 构建…"
for ($i = 0; $i -lt 15; $i++) {
  Start-Sleep -Seconds 8
  $b = Invoke-RestMethod "$Api/pages/builds/latest" -Headers $H -TimeoutSec 25
  if ($b.status -in @('built', 'errored')) { break }
}
Start-Sleep -Seconds 5
try {
  $r = Invoke-WebRequest $SiteUrl -TimeoutSec 25
  $title = ([regex]::Match($r.Content, '<title>(.*?)</title>')).Groups[1].Value
  "构建结果 : $($b.status)"
  "线上验证 : HTTP $($r.StatusCode)  标题「$title」"
} catch {
  "构建结果 : $($b.status)（线上暂未生效，可稍后用 -Status 复查）"
}
