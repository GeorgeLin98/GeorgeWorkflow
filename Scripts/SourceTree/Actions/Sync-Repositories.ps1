. (Join-Path (Split-Path $PSScriptRoot -Parent) "Lib\Common.ps1")
function Normalize-RepoPath { param([string]$Path) return [IO.Path]::GetFullPath($Path).TrimEnd('\') }
try {
    $config = Get-ToolkitConfig
    $bookmarksPath = Join-Path $env:LOCALAPPDATA "Atlassian\SourceTree\bookmarks.xml"
    Write-Section "同步 SourceTree 仓库列表"
    Write-Host "扫描目录：$($config.RootPath)"
    if (-not (Test-Path -LiteralPath $bookmarksPath)) { throw "找不到 SourceTree 配置文件：$bookmarksPath。请先手动添加至少一个本地仓库。" }
    $running = @(Get-Process SourceTree -ErrorAction SilentlyContinue)
    if ($running.Count -gt 0) {
        Write-Host ""
        Write-Host "SourceTree 当前仍在运行，脚本正在等待它完全退出。" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "现在请执行以下操作：" -ForegroundColor Cyan
        Write-Host "  1. 关闭 SourceTree 主窗口。"
        Write-Host "  2. 不要关闭这个 PowerShell（黑色）窗口。"
        Write-Host "  3. SourceTree 退出后，本窗口会自动继续同步。"
        Write-Host "  4. 同步完成后，脚本会自动重新打开 SourceTree。"
        Write-Host ""
        Write-Host "必须先关闭 SourceTree，是为了防止它用内存中的旧仓库列表覆盖脚本的修改。" -ForegroundColor DarkYellow
        Write-Host "正在等待 SourceTree 退出……" -ForegroundColor Yellow
        $running | Wait-Process
        Start-Sleep -Seconds 2
        Write-Host "已检测到 SourceTree 退出，开始扫描仓库。" -ForegroundColor Green
    }
    else {
        Write-Host "SourceTree 当前未运行，开始扫描仓库。" -ForegroundColor Green
    }
    $repos = @(Get-GitRepositories -RootPath $config.RootPath)
    if ($repos.Count -eq 0) { Write-Host "没有找到 Git 仓库。" -ForegroundColor Yellow; Wait-ForKey; exit 0 }
    [xml]$xml = Get-Content -LiteralPath $bookmarksPath -Raw -Encoding UTF8
    $pathNodes = @($xml.SelectNodes("//*[local-name()='Path']"))
    $templateNode = $pathNodes | ForEach-Object {$_.ParentNode} | Where-Object {
        $_ -and $_.SelectSingleNode("./*[local-name()='Path']") -and
        ($_.SelectSingleNode("./*[local-name()='Name']") -or $_.SelectSingleNode("./*[local-name()='RepoType']"))
    } | Select-Object -First 1
    if (-not $templateNode) { throw "无法识别 bookmarks.xml。请先手动添加一个本地 Git 仓库后重试。" }
    $invalidNodes = @($pathNodes | Where-Object {
        -not [string]::IsNullOrWhiteSpace($_.InnerText) -and
        -not (Test-GitWorkingCopy -Path $_.InnerText)
    })
    $existing = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($node in $pathNodes) {
        if (-not [string]::IsNullOrWhiteSpace($node.InnerText) -and (Test-GitWorkingCopy -Path $node.InnerText)) {
            try {[void]$existing.Add((Normalize-RepoPath $node.InnerText))}catch{}
        }
    }
    $newRepos = @($repos | Where-Object {-not $existing.Contains((Normalize-RepoPath $_))})
    if ($newRepos.Count -eq 0 -and $invalidNodes.Count -eq 0) { Write-Host "没有新增或失效仓库，SourceTree 已是最新。" -ForegroundColor Green }
    else {
        $backupPath = "$bookmarksPath.backup-$(Get-Date -Format yyyyMMdd-HHmmss)"; Copy-Item -LiteralPath $bookmarksPath -Destination $backupPath -Force
        Write-Host "已备份：$backupPath"; $parentNode = $templateNode.ParentNode

        foreach ($node in $invalidNodes) {
            $invalidPath = $node.InnerText
            [void]$node.ParentNode.ParentNode.RemoveChild($node.ParentNode)
            Write-Host "移除无效仓库：$invalidPath" -ForegroundColor Yellow
        }

        foreach ($repo in $newRepos) {
            $repo=Normalize-RepoPath $repo; $newNode=$templateNode.CloneNode($true)
            $pathElement=$newNode.SelectSingleNode("./*[local-name()='Path']"); $nameElement=$newNode.SelectSingleNode("./*[local-name()='Name']")
            $typeElement=$newNode.SelectSingleNode("./*[local-name()='RepoType']"); $idElement=$newNode.SelectSingleNode("./*[local-name()='Id']")
            if($pathElement){$pathElement.InnerText=$repo};if($nameElement){$nameElement.InnerText=Split-Path $repo -Leaf}
            if($typeElement){$typeElement.InnerText="Git"};if($idElement){$idElement.InnerText=[guid]::NewGuid().ToString()}
            [void]$parentNode.AppendChild($newNode); Write-Host "新增：$repo"
        }
        $settings=New-Object Xml.XmlWriterSettings; $settings.Indent=$true; $settings.Encoding=New-Object Text.UTF8Encoding($false)
        $writer=[Xml.XmlWriter]::Create($bookmarksPath,$settings);try{$xml.Save($writer)}finally{$writer.Dispose()}
        Write-Host "同步完成：新增 $($newRepos.Count) 个，移除无效 $($invalidNodes.Count) 个。" -ForegroundColor Green
    }
    if ($config.AutoRestartSourceTree) {
        $sourceTreeExe=@("$env:LOCALAPPDATA\SourceTree\SourceTree.exe","$env:LOCALAPPDATA\Atlassian\SourceTree\SourceTree.exe") | Where-Object {Test-Path -LiteralPath $_} | Select-Object -First 1
        if($sourceTreeExe){Start-Process $sourceTreeExe}else{Write-Host "未找到 SourceTree.exe，请手动重新打开 SourceTree。" -ForegroundColor Yellow}
    }
    Wait-ForKey
} catch { Write-Host ""; Write-Host $_.Exception.Message -ForegroundColor Red; Wait-ForKey; exit 1 }
