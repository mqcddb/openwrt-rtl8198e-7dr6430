# 一键发布 openwrt-rtl8198e 工程到 GitHub
# 用法:
#   $env:GITHUB_USER="USER"; $env:GITHUB_TOKEN="TOKEN"
#   powershell -ExecutionPolicy Bypass -File .\push_to_github.ps1 [-RepoName NAME] [-Private]
param(
    [string]$RepoName = "openwrt-rtl8198e-7dr6430",
    [string]$Owner = $env:GITHUB_USER,
    [string]$Token = $env:GITHUB_TOKEN,
    [string]$CommitEmail = "dev@example.com",
    [string]$CommitName = "OpenWrt Port Author",
    [switch]$Private
)

$ErrorActionPreference = "Stop"
$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not $Owner -or -not $Token) {
    throw "请设置 GITHUB_USER 与 GITHUB_TOKEN（或传 -Owner / -Token 参数）"
}

# 1) 确保 git 可用
$git = Get-Command git -ErrorAction SilentlyContinue
if (-not $git) {
    foreach ($p in @("C:\Program Files\Git\cmd\git.exe", "C:\Program Files\Git\bin\git.exe")) {
        if (Test-Path $p) { $git = [pscustomobject]@{ Source = $p }; break }
    }
}
if (-not $git) {
    Write-Output "未找到 git，尝试通过 winget 安装..."
    winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
    $env:PATH = "C:\Program Files\Git\cmd;$env:PATH"
    $git = Get-Command git -ErrorAction SilentlyContinue
}
if (-not $git) {
    Write-Output "未找到 git，尝试通过 choco 安装..."
    choco install git -y
    $env:PATH = "C:\Program Files\Git\cmd;$env:PATH"
    $git = Get-Command git -ErrorAction SilentlyContinue
}
if (-not $git) { throw "git 安装失败，请手工安装后重跑" }
$gitExe = $git.Source

# 2) 创建远程仓库（422 = 已存在，直接复用）
$headers = @{
    Authorization = "Bearer $Token"
    Accept        = "application/vnd.github+json"
    "User-Agent"  = "openwrt-rtl8198e-publish"
}
$body = @{
    name        = $RepoName
    private     = [bool]$Private
    description = "TP-Link TL-7DR6430 / BE6430 (RTL8198E Elnath) OpenWrt port skeleton + GPL register map"
    license     = "gpl-2.0"
} | ConvertTo-Json

try {
    $resp = Invoke-RestMethod -Method Post -Uri "https://api.github.com/user/repos" `
        -Headers $headers -Body $body -ContentType "application/json" -TimeoutSec 30
    Write-Output ("已创建仓库: " + $resp.html_url)
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 422) {
        Write-Output "仓库 $Owner/$RepoName 已存在，直接推送"
    } else {
        throw ("创建仓库失败: " + $_.Exception.Message)
    }
}

# 3) 本地仓库初始化与提交
Push-Location $RepoDir
try {
    & $gitExe init -b main | Out-Null
    & $gitExe config user.name $CommitName
    & $gitExe config user.email $CommitEmail
    & $gitExe add -A
    $status = & $gitExe status --porcelain
    if ($status) {
        & $gitExe commit -m "Add TL-7DR6430 OpenWrt port skeleton with GPL RTL9607F/RTL8198E DTS register map" | Out-Null
        Write-Output "已生成本地提交"
    } else {
        Write-Output "无新增改动，跳过提交"
    }

    $authRemote = "https://x-access-token:${Token}@github.com/${Owner}/${RepoName}.git"
    $cleanRemote = "https://github.com/${Owner}/${RepoName}.git"
    & $gitExe remote remove origin 2>$null
    & $gitExe remote add origin $authRemote
    try {
        & $gitExe push -u origin main
    } finally {
        # 绝不把 token 留在 .git/config
        & $gitExe remote set-url origin $cleanRemote
    }
    Write-Output ("推送完成: " + $cleanRemote)
} finally {
    Pop-Location
}
