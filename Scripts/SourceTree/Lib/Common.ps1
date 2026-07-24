$ErrorActionPreference = "Stop"

# Keep both script files and captured output in UTF-8. This matches the
# SourceTree Custom Action output behavior on this machine.
$script:SourceTreeOutputEncoding = New-Object System.Text.UTF8Encoding($false)
[Console]::OutputEncoding = $script:SourceTreeOutputEncoding
$OutputEncoding = $script:SourceTreeOutputEncoding

function Get-ToolkitConfig {
    $configPath = Join-Path (Split-Path $PSScriptRoot -Parent) "Config.json"
    if (-not (Test-Path -LiteralPath $configPath)) { throw "找不到配置文件：$configPath" }
    $config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace($config.RootPath)) { throw "Config.json 中的 RootPath 不能为空。" }
    $config.RootPath = [IO.Path]::GetFullPath($config.RootPath).TrimEnd('\')
    if (-not (Test-Path -LiteralPath $config.RootPath -PathType Container)) { throw "仓库根目录不存在：$($config.RootPath)" }
    if ([string]::IsNullOrWhiteSpace($config.GitPath)) { $config.GitPath = "git" }
    if (-not $config.MaxParallel) { $config | Add-Member -NotePropertyName MaxParallel -NotePropertyValue 6 }
    return $config
}

function Test-GitCommand {
    param([Parameter(Mandatory = $true)][string]$GitPath)
    try { $null = & $GitPath --version 2>&1; if ($LASTEXITCODE -ne 0) { throw "Git 命令执行失败。" } }
    catch { throw "无法执行 Git：$GitPath。请确认 Git 已安装并加入 PATH，或修改 Config.json 中的 GitPath。" }
}

function Test-GitWorkingCopy {
    param([string]$Path)
    $gitMarker = Join-Path $Path ".git"
    if (Test-Path -LiteralPath $gitMarker -PathType Leaf) { return $true }
    if (Test-Path -LiteralPath $gitMarker -PathType Container) {
        return ((Test-Path -LiteralPath (Join-Path $gitMarker "HEAD") -PathType Leaf) -and
                (Test-Path -LiteralPath (Join-Path $gitMarker "config") -PathType Leaf))
    }
    return $false
}

function Get-GitRepositories {
    param([Parameter(Mandatory = $true)][string]$RootPath)
    $repos = New-Object System.Collections.Generic.List[string]

    if (Test-GitWorkingCopy -Path $RootPath) { $repos.Add($RootPath) }
    Get-ChildItem -LiteralPath $RootPath -Directory -Recurse -Force -ErrorAction SilentlyContinue |
        Where-Object { Test-GitWorkingCopy -Path $_.FullName } |
        ForEach-Object { $repos.Add($_.FullName) }
    return @($repos | Sort-Object -Unique)
}

function Get-SourceTreeRepositories {
    param([switch]$ShowInvalid)
    $bookmarksPath = Join-Path $env:LOCALAPPDATA "Atlassian\SourceTree\bookmarks.xml"
    if (-not (Test-Path -LiteralPath $bookmarksPath -PathType Leaf)) {
        throw "找不到 SourceTree 仓库列表：$bookmarksPath"
    }
    [xml]$xml = Get-Content -LiteralPath $bookmarksPath -Raw -Encoding UTF8
    $paths = @($xml.SelectNodes("//*[local-name()='Path']") | ForEach-Object { $_.InnerText } |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Sort-Object -Unique)
    $valid = @($paths | Where-Object { Test-GitWorkingCopy -Path $_ })
    $invalid = @($paths | Where-Object { -not (Test-GitWorkingCopy -Path $_) })
    if ($ShowInvalid) {
        foreach ($path in $invalid) {
            Write-Host "SourceTree 列表中存在无效仓库，已跳过：$path" -ForegroundColor Yellow
        }
    }
    return $valid
}

function Wait-ForKey {
    param([string]$Message = "按任意键关闭窗口...")
    if ([Environment]::UserInteractive -and -not [Console]::IsInputRedirected) {
        Write-Host ""; Write-Host $Message -ForegroundColor DarkGray
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    }
}

function Write-Section {
    param([string]$Title)
    Write-Host ""; Write-Host ("=" * 72) -ForegroundColor DarkCyan
    Write-Host $Title -ForegroundColor Cyan
    Write-Host ("=" * 72) -ForegroundColor DarkCyan
}
