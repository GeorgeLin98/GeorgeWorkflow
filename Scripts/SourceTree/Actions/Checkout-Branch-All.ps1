param([string]$Branch)

. (Join-Path (Split-Path $PSScriptRoot -Parent) "Lib\Common.ps1")

function Get-BranchName {
    param([string]$ProvidedBranch)
    if (-not [string]::IsNullOrWhiteSpace($ProvidedBranch)) { return $ProvidedBranch.Trim() }
    Add-Type -AssemblyName Microsoft.VisualBasic
    $value = [Microsoft.VisualBasic.Interaction]::InputBox(
        "请输入要切换到的分支名，例如 develop、main 或 release。",
        "Checkout Branch All",
        ""
    )
    return $value.Trim()
}

function Invoke-GitCommand {
    param(
        [string]$GitPath,
        [string]$RepositoryPath,
        [string[]]$Arguments
    )

    $previousErrorActionPreference = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $commandOutput = & $GitPath -C $RepositoryPath @Arguments 2>&1
        $commandExitCode = $LASTEXITCODE
    }
    catch {
        $commandOutput = @($_.Exception.Message)
        $commandExitCode = 1
    }
    finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }

    return [pscustomobject]@{
        ExitCode = $commandExitCode
        Output   = @($commandOutput)
    }
}

try {
    $config = Get-ToolkitConfig; Test-GitCommand -GitPath $config.GitPath
    $repos = @(Get-SourceTreeRepositories)
    $branchName = Get-BranchName -ProvidedBranch $Branch
    if ([string]::IsNullOrWhiteSpace($branchName)) {
        Write-Host "已取消，未对任何仓库执行操作。" -ForegroundColor Yellow
        exit 0
    }
    Write-Section "Checkout Branch All"; Write-Host "目标分支：$branchName"; Write-Host "仓库数：$($repos.Count)"
    $results = foreach ($repo in $repos) {
        $name = Split-Path $repo -Leaf
        $localBranch = Invoke-GitCommand -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("show-ref", "--verify", "--quiet", "refs/heads/$branchName")
        $remoteBranch = Invoke-GitCommand -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("show-ref", "--verify", "--quiet", "refs/remotes/origin/$branchName")

        if ($localBranch.ExitCode -ne 0 -and $remoteBranch.ExitCode -ne 0) {
            [pscustomobject]@{Repository=$name;Path=$repo;BranchExists=$false;Result="不存在";Detail="本地和 origin 均没有该分支"}
            continue
        }

        $currentBranchResult = Invoke-GitCommand -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("branch", "--show-current")
        $currentBranch = ($currentBranchResult.Output -join "").Trim()
        if ($currentBranchResult.ExitCode -eq 0 -and $currentBranch -eq $branchName) {
            [pscustomobject]@{Repository=$name;Path=$repo;BranchExists=$true;Result="已经切换";Detail="当前已在目标分支"}
            continue
        }

        $statusResult = Invoke-GitCommand -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("status", "--porcelain")
        if ($statusResult.ExitCode -ne 0) {
            [pscustomobject]@{Repository=$name;Path=$repo;BranchExists=$true;Result="失败";Detail="无法读取仓库状态"}
            continue
        }
        if ($statusResult.Output.Count -gt 0) {
            [pscustomobject]@{Repository=$name;Path=$repo;BranchExists=$true;Result="存在未提交";Detail="未切换，以免影响本地修改"}
            continue
        }

        if ($localBranch.ExitCode -eq 0) {
            $checkoutResult = Invoke-GitCommand -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("checkout", $branchName)
        }
        else {
            $checkoutResult = Invoke-GitCommand -GitPath $config.GitPath -RepositoryPath $repo -Arguments @("checkout", "-b", $branchName, "--track", "origin/$branchName")
        }

        [pscustomobject]@{
            Repository   = $name
            Path         = $repo
            BranchExists = $true
            Result       = $(if ($checkoutResult.ExitCode -eq 0){"已经切换"}else{"失败"})
            Detail       = ($checkoutResult.Output -join " ")
        }
    }

    $existingResults = @($results | Where-Object BranchExists)
    $missingResults = @($results | Where-Object { -not $_.BranchExists })

    Write-Section "存在目标分支的仓库"
    if ($existingResults.Count -gt 0) { $existingResults | Format-Table Repository,Path,Result,Detail -AutoSize -Wrap }
    else { Write-Host "没有仓库存在该分支。" -ForegroundColor Yellow }

    Write-Section "不存在目标分支的仓库"
    if ($missingResults.Count -gt 0) { $missingResults | Format-Table Repository,Path,Result,Detail -AutoSize -Wrap }
    else { Write-Host "无" -ForegroundColor Green }

    Write-Section "汇总"
    Write-Host "已经切换：$(@($results | Where-Object Result -eq '已经切换').Count)" -ForegroundColor Green
    Write-Host "存在未提交：$(@($results | Where-Object Result -eq '存在未提交').Count)" -ForegroundColor Yellow
    Write-Host "不存在：$(@($results | Where-Object Result -eq '不存在').Count)" -ForegroundColor Yellow
    Write-Host "失败：$(@($results | Where-Object Result -eq '失败').Count)" -ForegroundColor Red
    Wait-ForKey
} catch { Write-Host ""; Write-Host $_.Exception.Message -ForegroundColor Red; Wait-ForKey; exit 1 }
