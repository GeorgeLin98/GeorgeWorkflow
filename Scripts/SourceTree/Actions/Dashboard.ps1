. (Join-Path (Split-Path $PSScriptRoot -Parent) "Lib\Common.ps1")

function Invoke-GitQuery {
    param(
        [string]$GitPath,
        [string]$RepositoryPath,
        [string[]]$Arguments
    )
    $process = $null
    try {
        $quotedArguments = @($Arguments | ForEach-Object {
            '"' + ([string]$_).Replace('"', '\"') + '"'
        }) -join " "

        $startInfo = New-Object System.Diagnostics.ProcessStartInfo
        $startInfo.FileName = $GitPath
        $startInfo.Arguments = $quotedArguments
        $startInfo.WorkingDirectory = $RepositoryPath
        $startInfo.UseShellExecute = $false
        $startInfo.CreateNoWindow = $true
        $startInfo.RedirectStandardOutput = $true
        $startInfo.RedirectStandardError = $true
        $startInfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8
        $startInfo.StandardErrorEncoding = [System.Text.Encoding]::UTF8

        $process = New-Object System.Diagnostics.Process
        $process.StartInfo = $startInfo
        [void]$process.Start()
        $standardOutput = $process.StandardOutput.ReadToEnd()
        $standardError = $process.StandardError.ReadToEnd()
        $process.WaitForExit()

        $queryExitCode = $process.ExitCode
        $queryOutput = @($standardOutput -split "`r?`n" | Where-Object { $_ -ne "" })
    }
    catch {
        $queryOutput = @($_.Exception.Message)
        $standardError = $_.Exception.Message
        $queryExitCode = 1
    }
    finally {
        if ($process) { $process.Dispose() }
    }
    return [pscustomobject]@{ ExitCode=$queryExitCode; Output=@($queryOutput); Error=$standardError }
}

try {
    $config = Get-ToolkitConfig; Test-GitCommand -GitPath $config.GitPath
    $repos = @(Get-SourceTreeRepositories)
    $rows = foreach ($repo in $repos) {
        $name = Split-Path $repo -Leaf
        $branchResult = Invoke-GitQuery -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("branch", "--show-current")
        $branch = ($branchResult.Output -join "").Trim(); if (-not $branch) {$branch="(detached)"}

        $statusResult = Invoke-GitQuery -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("status", "--porcelain")
        $worktree = if ($statusResult.ExitCode -ne 0){"Error"}elseif($statusResult.Output.Count -gt 0){"Modified"}else{"Clean"}
        $ahead=0; $behind=0; $upstream="-"

        $upstreamResult = Invoke-GitQuery -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("rev-parse", "--abbrev-ref", "--symbolic-full-name", "@{u}")
        if ($upstreamResult.ExitCode -eq 0) {
            $upstream = ($upstreamResult.Output -join "").Trim()
            $countsResult = Invoke-GitQuery -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("rev-list", "--left-right", "--count", "$upstream...HEAD")
            if ($countsResult.ExitCode -eq 0) {
                $parts = (($countsResult.Output -join "").Trim()) -split "\s+"
                if ($parts.Count -ge 2){$behind=[int]$parts[0];$ahead=[int]$parts[1]}
            }
        }
        [pscustomobject]@{Repository=$name;Path=$repo;Branch=$branch;Worktree=$worktree;Ahead=$ahead;Behind=$behind;Upstream=$upstream}
    }
    $displayRows = @($rows | Sort-Object @{Expression={
        if ($_.Worktree -eq "Error") { 0 }
        elseif ($_.Worktree -eq "Modified") { 1 }
        elseif ($_.Behind -gt 0) { 2 }
        elseif ($_.Ahead -gt 0) { 3 }
        else { 4 }
    }},Repository,Path | ForEach-Object {
        $syncState = if ($_.Behind -gt 0 -and $_.Ahead -gt 0) { "落后 $($_.Behind)，领先 $($_.Ahead)" }
            elseif ($_.Behind -gt 0) { "落后 $($_.Behind)" }
            elseif ($_.Ahead -gt 0) { "领先 $($_.Ahead)" }
            else { "已同步" }
        $status = if ($_.Worktree -eq "Error") { "查询失败" }
            elseif ($_.Worktree -eq "Modified") { "有本地修改" }
            elseif ($_.Behind -gt 0) { "需要更新" }
            elseif ($_.Ahead -gt 0) { "有待推送" }
            else { "正常" }
        [pscustomobject][ordered]@{
            状态     = $status
            模块     = $_.Repository
            分支     = $_.Branch
            同步状态 = $syncState
            上游     = $_.Upstream
            完整路径 = $_.Path
        }
    })

    $attentionRows = @($displayRows | Where-Object { $_.状态 -ne "正常" })
    $normalRows = @($displayRows | Where-Object { $_.状态 -eq "正常" })

    Write-Section "Repository Dashboard"
    Write-Host "仓库来源：SourceTree 仓库列表"
    Write-Host "有效仓库数：$($displayRows.Count)"

    Write-Section "需要关注 ($($attentionRows.Count))"
    if ($attentionRows.Count -eq 0) {
        Write-Host "全部仓库状态正常。" -ForegroundColor Green
    }
    foreach ($row in $attentionRows) {
        $color = if ($row.状态 -eq "查询失败") { "Red" } else { "Yellow" }
        Write-Host "[$($row.状态) | $($row.同步状态)] $($row.模块)" -ForegroundColor $color
        Write-Host "  分支：$($row.分支)"
        Write-Host "  路径：$($row.完整路径)"
        Write-Host "  上游：$($row.上游)"
        Write-Host ""
    }

    Write-Section "状态正常 ($($normalRows.Count))"
    foreach ($row in $normalRows) {
        Write-Host "[正常] $($row.模块)" -ForegroundColor Green
        Write-Host "  分支：$($row.分支)"
        Write-Host "  路径：$($row.完整路径)"
    }

    Write-Section "汇总"
    Write-Host "仓库总数：$($displayRows.Count)"
    Write-Host "需要关注：$($attentionRows.Count)" -ForegroundColor Yellow
    Write-Host "状态正常：$($normalRows.Count)" -ForegroundColor Green
}
catch {
    Write-Host ""
    Write-Host "Dashboard 执行失败：$($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
