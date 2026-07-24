# 快捷键与代码导航

## 快捷键总览

> 以下快捷键均由 IDEA 快捷键插件或 IDE 内置提供，无需额外配置。仅 `keybindings.json` 和 AutoHotkey 脚本需要手动配置。

### 查找与定位

| 快捷键 | 功能 | 来源 | 备注 |
|--------|------|------|------|
| `Ctrl+Click` | 跳转到定义 | IDE 内置 | 未做任何修改 |
| `Ctrl+N` | 查找类 | IDEA 快捷键插件 | 对应 IDEA 的 Go to Class |
| `Ctrl+Shift+N` | 查找文件 | IDEA 快捷键插件 | 对应 IDEA 的 Go to File |
| 双击 `Shift` | 全局搜索 | IDEA 快捷键插件 | 对应 IDEA 的 Search Everywhere |
| `Ctrl+Alt+Left` | 导航后退 | IDEA 快捷键插件 | |
| `Ctrl+Alt+Right` | 导航前进 | IDEA 快捷键插件 | |
| `Ctrl+Alt+B` | 跳转到实现 | IDEA 快捷键插件 | 对应 IDEA 的 Go to Implementation |
| `Ctrl+Alt+Click` | 跳转到实现 | AutoHotkey 脚本 | 需配置，实际调用 Ctrl+Alt+B |
| `Ctrl+M` | 查找引用 | keybindings.json | 需配置，左侧面板展示 |
| `Ctrl+Alt+H` | 调用层级 | IDEA 快捷键插件 | 光标需在方法上 |
| `Ctrl+Shift+O` | 当前文件符号 | IDEA 快捷键插件 | 大文件里快速定位方法 |
| `Ctrl+H` | 类型层级（继承关系） | keybindings.json | 需配置，光标需在类名上 |

### 代码编辑

| 快捷键 | 功能 | 来源 | 备注 |
|--------|------|------|------|
| `Alt+Enter` | Quick Fix | IDEA 快捷键插件 | 触发 import、修复警告 |
| `Ctrl+Alt+L` | 格式化代码 | IDEA 快捷键插件 | AI 生成代码后整理格式 |
| `Shift+F6` | 重命名 | IDEA 快捷键插件 | 重构时批量改名 |
| `Ctrl+Y` | 删除行 | IDEA 快捷键插件 | |
| `Ctrl+D` | 复制行 | IDEA 快捷键插件 | |
| `Ctrl+Alt+M` | 提取方法 | IDEA 快捷键插件 | 选中代码块后使用 |

## keybindings.json 自定义快捷键

需要在 `keybindings.json` 中手动配置的快捷键（IDEA 插件未覆盖或需要自定义的）：

```json
[
  {
    "key": "ctrl+m",
    "command": "references-view.findReferences",
    "when": "editorTextFocus"
  },
  {
    "key": "ctrl+h",
    "command": "java.action.showTypeHierarchy",
    "when": "editorLangId == java && javaLSReady && editorTextFocus"
  }
]
```

| 快捷键 | 功能 | 说明 |
|--------|------|------|
| `Ctrl+M` | 查找引用（Find Usages） | 替代 IDEA 的 `Alt+F7`，更好按 |
| `Ctrl+H` | 类型层级（继承关系） | 覆盖 VS Code 原生的 Replace，仅在 Java 文件生效 |

## Ctrl+Alt+Click 鼠标导航（需要 AutoHotkey 脚本）

VS Code 系 IDE 不支持在 `keybindings.json` 中绑定鼠标组合键，因此 `Ctrl+Alt+左键` 需要通过 AutoHotkey v2 脚本在 Windows 层实现。

AutoHotkey 官网下载：https://www.autohotkey.com/ （安装时选择 v2 版本）

**脚本位置**：[scripts/ctrl-alt-click.ahk](../scripts/ctrl-alt-click.ahk)

**工作原理**：
1. 拦截 `Ctrl+Alt+左键`
2. 释放修饰键，发送普通点击放置光标
3. 发送 `Ctrl+Alt+B`（触发 IDE 中的"转到实现"）

**配置步骤**：
1. 修改脚本顶部 `targetExes` 列表，添加你的 IDE 进程名（已预置 QoderCN、Trae、VS Code）
2. 用 `AutoHotkey64.exe` 运行脚本
3. 创建 Windows 登录启动快捷方式，实现开机自启
4. 确认 `AutoHotkey64` 进程保持运行

> 切换 IDE 时只需修改脚本中的 `targetExes` 列表，无需其他改动。
