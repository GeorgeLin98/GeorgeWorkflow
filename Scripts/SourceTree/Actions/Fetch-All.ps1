. (Join-Path (Split-Path $PSScriptRoot -Parent) "Lib\Common.ps1")

function Invoke-GitProcess {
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
        $stdout = $process.StandardOutput.ReadToEnd()
        $stderr = $process.StandardError.ReadToEnd()
        $process.WaitForExit()
        return [pscustomobject]@{
            ExitCode = $process.ExitCode
            Output = (($stdout + $stderr).Trim())
        }
    }
    catch {
        return [pscustomobject]@{ ExitCode=1; Output=$_.Exception.Message }
    }
    finally {
        if ($process) { $process.Dispose() }
    }
}

try {
    $config = Get-ToolkitConfig
    Test-GitCommand -GitPath $config.GitPath
    $repos = @(Get-SourceTreeRepositories)

    Write-Section "Update All（当前分支 + master）"
    Write-Host "仓库来源：SourceTree 仓库列表"
    Write-Host "有效仓库数：$($repos.Count)"

    $results = foreach ($repo in $repos) {
        $name = Split-Path $repo -Leaf
        Write-Host "正在更新：$name"
        $details = New-Object System.Collections.Generic.List[string]

        $fetch = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("fetch", "--all", "--prune", "--tags")
        if ($fetch.ExitCode -ne 0) {
            [pscustomobject]@{Repository=$name;Path=$repo;Current="Fetch 失败";Master="未执行";Return="未切换";Success=$false;Detail=$fetch.Output}
            continue
        }

        $branchResult = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("branch", "--show-current")
        $originalBranch = $branchResult.Output.Trim()
        if ([string]::IsNullOrWhiteSpace($originalBranch)) {
            [pscustomobject]@{Repository=$name;Path=$repo;Current="detached HEAD，未 Pull";Master="未执行";Return="未切换";Success=$false;Detail="无法确定当前分支"}
            continue
        }

        # 不提前拦截未提交修改。Git 能安全快进时允许 Pull；不能操作时由 Git 拒绝。
        $upstream = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("rev-parse", "--abbrev-ref", "--symbolic-full-name", "@{u}")
        if ($upstream.ExitCode -ne 0) {
            $currentUpdate = "$originalBranch 无上游，未 Pull"
            $currentSuccess = $true
        }
        else {
            $behindResult = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("rev-list", "--count", "HEAD..@{u}")
            $behind = if ($behindResult.ExitCode -eq 0) { [int]$behindResult.Output.Trim() } else { -1 }
            if ($behind -eq 0) {
                $currentUpdate = "$originalBranch 已是最新"
                $currentSuccess = $true
            }
            elseif ($behind -gt 0) {
                $pullCurrent = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("pull", "--ff-only")
                $currentUpdate = if($pullCurrent.ExitCode -eq 0){"$originalBranch 已 Pull（$behind 个提交）"}else{"$originalBranch Pull 失败"}
                $currentSuccess = ($pullCurrent.ExitCode -eq 0)
                if (-not $currentSuccess) { $details.Add($pullCurrent.Output) }
            }
            else {
                $currentUpdate = "$originalBranch 无法比较远程状态"
                $currentSuccess = $false
                $details.Add($behindResult.Output)
            }
        }

        if ($originalBranch -eq "master") {
            $masterUpdate = $currentUpdate
            $masterSuccess = $currentSuccess
            $returnStatus = "当前即 master"
        }
        else {
            $originMaster = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("show-ref", "--verify", "--quiet", "refs/remotes/origin/master")
            if ($originMaster.ExitCode -ne 0) {
                $masterUpdate = "origin/master 不存在"
                $masterSuccess = $true
                $returnStatus = "保持 $originalBranch"
            }
            else {
                $localMaster = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("show-ref", "--verify", "--quiet", "refs/heads/master")
                if ($localMaster.ExitCode -eq 0) {
                    $checkoutMaster = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("checkout", "master")
                }
                else {
                    $checkoutMaster = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("checkout", "-b", "master", "--track", "origin/master")
                }

                if ($checkoutMaster.ExitCode -ne 0) {
                    $masterUpdate = "无法切换到 master，未 Pull"
                    $masterSuccess = $false
                    $details.Add($checkoutMaster.Output)
                }
                else {
                    $fetchMaster = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("fetch", "origin", "master")
                    $masterBehindResult = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("rev-list", "--count", "HEAD..origin/master")
                    $masterBehind = if ($masterBehindResult.ExitCode -eq 0) { [int]$masterBehindResult.Output.Trim() } else { -1 }
                    if ($fetchMaster.ExitCode -ne 0) {
                        $masterUpdate = "master Fetch 失败"
                        $masterSuccess = $false
                        $details.Add($fetchMaster.Output)
                    }
                    elseif ($masterBehind -eq 0) {
                        $masterUpdate = "master 已是最新"
                        $masterSuccess = $true
                    }
                    elseif ($masterBehind -gt 0) {
                        $pullMaster = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("pull", "--ff-only", "origin", "master")
                        $masterUpdate = if($pullMaster.ExitCode -eq 0){"master 已 Pull（$masterBehind 个提交）"}else{"master Pull 失败"}
                        $masterSuccess = ($pullMaster.ExitCode -eq 0)
                        if (-not $masterSuccess) { $details.Add($pullMaster.Output) }
                    }
                    else {
                        $masterUpdate = "master 无法比较远程状态"
                        $masterSuccess = $false
                        $details.Add($masterBehindResult.Output)
                    }
                }

                # 无论 master 更新是否成功，都尝试回到执行前的分支。
                $returnResult = Invoke-GitProcess -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("checkout", $originalBranch)
                $returnStatus = if($returnResult.ExitCode -eq 0){"已返回 $originalBranch"}else{"返回 $originalBranch 失败"}
                $returnSuccess = ($returnResult.ExitCode -eq 0)
                if (-not $returnSuccess) { $details.Add($returnResult.Output) }
            }
        }

        if ($originalBranch -eq "master" -or $originMaster.ExitCode -ne 0) { $returnSuccess = $true }
        [pscustomobject]@{
            Repository=$name;Path=$repo;Current=$currentUpdate;Master=$masterUpdate;Return=$returnStatus
            Success=($currentSuccess -and $masterSuccess -and $returnSuccess)
            Detail=($details -join " | ")
        }
    }

    Write-Section "更新结果"
    foreach ($item in $results) {
        $color = if ($item.Success) { "Green" } else { "Red" }
        Write-Host "[$($item.Repository)]" -ForegroundColor $color
        Write-Host "  当前分支：$($item.Current)"
        Write-Host "  master：$($item.Master)"
        Write-Host "  返回分支：$($item.Return)"
        Write-Host "  路径：$($item.Path)"
        if (-not $item.Success -and $item.Detail) { Write-Host "  原因：$($item.Detail)" -ForegroundColor Red }
    }

    $success = @($results | Where-Object Success)
    $failed = @($results | Where-Object {-not $_.Success})
    Write-Section "汇总"
    Write-Host "成功：$($success.Count)" -ForegroundColor Green
    Write-Host "失败：$($failed.Count)" -ForegroundColor $(if($failed.Count){"Red"}else{"Green"})
    if ($failed.Count -gt 0) { exit 1 }
}
catch {
    Write-Host ""
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
