# SourceTree Toolkit

## 目录结构

```text
SourceTree
├── Config.json
├── Actions
│   ├── Fetch-All.ps1
│   ├── Sync-Repositories.ps1
│   ├── Checkout-Branch-All.ps1
│   └── Dashboard.ps1
└── Lib
    └── Common.ps1
```

- `Config.json`：唯一需要维护的配置，`RootPath` 是用于发现新仓库的根目录。
- `Actions`：SourceTree 自定义操作使用的脚本。
- `Lib`：所有操作共用的函数，不需要直接运行。

## SourceTree 自定义操作

除同步仓库外，Script to run 使用：

```text
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe
```

Parameters 分别使用：

```text
-NoProfile -ExecutionPolicy Bypass -File "D:\Scripts\SourceTree\Actions\Fetch-All.ps1"
-NoProfile -ExecutionPolicy Bypass -File "D:\Scripts\SourceTree\Actions\Dashboard.ps1"
```

Dashboard 的分组结果直接显示在 SourceTree 自定义操作输出框中。

`Fetch-All.ps1` 现在执行安全更新：先 Fetch 并比较远程提交；有新提交时才执行 `pull --ff-only`。当前为其他分支时会先更新当前分支，再切换到 `master` 更新，最后返回原分支。脚本不会仅因存在未提交修改而跳过；Git 能安全更新就继续，Git 拒绝或无法快进时才报告失败。

批量切换分支的 Parameters：

```text
-NoProfile -ExecutionPolicy Bypass -File "D:\Scripts\SourceTree\Actions\Checkout-Branch-All.ps1"
```

脚本会弹出一个分支名输入对话框，执行结果继续显示在 SourceTree 输出框中，不会打开黑色 PowerShell 窗口。

同步仓库的 Parameters：

```text
-NoProfile -ExecutionPolicy Bypass -File "D:\Scripts\SourceTree\Actions\Sync-Repositories.ps1"
```

同步输出显示在 SourceTree 的自定义操作输出框中。看到关闭提示后关闭 SourceTree 主程序，脚本会继续同步；完成后 SourceTree 会自动重新打开。
