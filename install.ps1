#Requires -Version 5.1
<#
.SYNOPSIS
  Anonymous installer for yy-claude (downloads latest GitHub Release and verifies SHA-256).
.EXAMPLE
  irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1 | iex
.EXAMPLE
  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/carroxaitech/yy-claude/main/install.ps1))) -Dir D:\Apps\yy-claude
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
Write-Host "[yy-claude] Fetching latest release manifest..." -ForegroundColor Cyan
$manifest = Invoke-RestMethod -Uri $manifestUrl -Headers @{ 'User-Agent' = 'yy-claude-installer' }
$asset = if ($WithTerminal) { $manifest.assets.wt } else { $manifest.assets.standard }
if (-not $asset -or -not $asset.url) {
    throw "No matching release asset found in latest.json."
}

Write-Host ("[yy-claude] Version {0}: {1} ({2:N1} MB)" -f $manifest.version, $asset.name, ($asset.size / 1MB)) -ForegroundColor Green
$tmpZip = Join-Path $env:TEMP ("yy-claude-" + [guid]::NewGuid().ToString('N') + ".zip")
$tmpExtract = Join-Path $env:TEMP ("yy-claude-extract-" + [guid]::NewGuid().ToString('N'))

try {
    $dlUrl = Wrap-Url $asset.url
    Write-Host "[yy-claude] Downloading..."
    Invoke-WebRequest -Uri $dlUrl -OutFile $tmpZip -UseBasicParsing

    if ($asset.sha256) {
        $actual = (Get-FileHash -LiteralPath $tmpZip -Algorithm SHA256).Hash.ToLower()
        if ($actual -ne $asset.sha256.ToLower()) {
            throw "SHA-256 mismatch (expected $($asset.sha256), got $actual)"
        }
        Write-Host "[yy-claude] SHA-256 verified" -ForegroundColor Green
    }

    Expand-Archive -LiteralPath $tmpZip -DestinationPath $tmpExtract -Force
    New-Item -ItemType Directory -Force -Path $Dir | Out-Null

    # Update binaries & templates without overwriting existing user configs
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

    # Bootstrap real config files from .example templates on first install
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
    Write-Host "[yy-claude] Installed to: $Dir" -ForegroundColor Green
    Write-Host "Next steps:"
    Write-Host "  1. Edit $cfgReal and fill in your API url and key"
    Write-Host "  2. (Optional) Edit $dockReal or press [h] in the menu to configure your remote Hub"
    Write-Host "  3. Run $Dir\start.bat to start; press [u] in the menu anytime to self-update"
} finally {
    Remove-Item -LiteralPath $tmpZip -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $tmpExtract -Recurse -Force -ErrorAction SilentlyContinue
}
