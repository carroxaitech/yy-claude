#Requires -Version 5.1
<#
.SYNOPSIS
  yy-claude 免登录安装与首次初始化脚本（从 GitHub Releases 拉取最新版本并校验 SHA-256）。
.EXAMPLE
  irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1 | iex
.EXAMPLE
  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1))) -Dir D:\Tools\yy-claude -WithTerminal
#>
param(
    [string]$Dir = (Join-Path $env:USERPROFILE 'yy-claude'),
    [switch]$WithTerminal,
    [string]$Mirror = '',
    [string]$Repo = 'carroxaitech/yy-claude'
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Wrap-Url([string]$Url) {
    if (-not $Mirror) { return $Url }
    $m = $Mirror.TrimEnd('/')
    return "$m/$Url"
}

$manifestUrl = Wrap-Url "https://github.com/$Repo/releases/latest/download/latest.json"
Write-Host "[yy-claude] 正在获取最新版本清单..." -ForegroundColor Cyan
$manifest = Invoke-RestMethod -Uri $manifestUrl -Headers @{ 'User-Agent' = 'yy-claude-installer' }
$asset = if ($WithTerminal) { $manifest.assets.wt } else { $manifest.assets.standard }
if (-not $asset -or -not $asset.url) {
    throw "未在 latest.json 中找到匹配的发布包。"
}

Write-Host ("[yy-claude] 版本 {0}：{1} ({2:N1} MB)" -f $manifest.version, $asset.name, ($asset.size / 1MB)) -ForegroundColor Green
$tmpZip = Join-Path $env:TEMP ("yy-claude-" + [guid]::NewGuid().ToString('N') + ".zip")
$tmpExtract = Join-Path $env:TEMP ("yy-claude-extract-" + [guid]::NewGuid().ToString('N'))

try {
    $dlUrl = Wrap-Url $asset.url
    Write-Host "[yy-claude] 正在下载..."
    Invoke-WebRequest -Uri $dlUrl -OutFile $tmpZip -UseBasicParsing

    if ($asset.sha256) {
        $actual = (Get-FileHash -LiteralPath $tmpZip -Algorithm SHA256).Hash.ToLower()
        if ($actual -ne $asset.sha256.ToLower()) {
            throw "SHA-256 校验失败（期望 $($asset.sha256)，实际 $actual）"
        }
        Write-Host "[yy-claude] SHA-256 校验通过" -ForegroundColor Green
    }

    Expand-Archive -LiteralPath $tmpZip -DestinationPath $tmpExtract -Force
    New-Item -ItemType Directory -Force -Path $Dir | Out-Null

    # 覆盖程序与模板，保护用户已有配置不被覆盖
    $protected = @(
        'launcher.config.ini',
        'data\config.json'
    )
    Get-ChildItem -LiteralPath $tmpExtract -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($tmpExtract.Length).TrimStart('\')
        $low = $rel.ToLower()
        $dest = Join-Path $Dir $rel
        if ((Test-Path -LiteralPath $dest) -and (
            ($protected -contains $low) -or
            ($low.StartsWith('profiles\') -and $low.EndsWith('.cfg')) -or
            $low.StartsWith('data\state\')
        )) {
            return
        }
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
        Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
    }

    # 首次安装自动从 .example 初始化实际配置文件
    $cfgExample = Join-Path $Dir 'profiles\yy-claude.cfg.example'
    $cfgReal = Join-Path $Dir 'profiles\yy-claude.cfg'
    if ((Test-Path $cfgExample) -and -not (Test-Path $cfgReal)) {
        Copy-Item -LiteralPath $cfgExample -Destination $cfgReal
    }
    $dockExample = Join-Path $Dir 'data\config.json.example'
    $dockReal = Join-Path $Dir 'data\config.json'
    if ((Test-Path $dockExample) -and -not (Test-Path $dockReal)) {
        Copy-Item -LiteralPath $dockExample -Destination $dockReal
    }

    Write-Host ""
    Write-Host "[yy-claude] 安装完成：$Dir" -ForegroundColor Green
    Write-Host "下一步："
    Write-Host "  1. 编辑 $cfgReal ，填入你的 API 地址（url）和 API Key（key）"
    Write-Host "  2. 如需手机远程控制，编辑 $dockReal 或启动后按 h 填入 Hub 地址与令牌"
    Write-Host "  3. 双击 $Dir\start.bat 启动；后续在菜单按 u 即可自动更新"
} finally {
    Remove-Item -LiteralPath $tmpZip -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $tmpExtract -Recurse -Force -ErrorAction SilentlyContinue
}
