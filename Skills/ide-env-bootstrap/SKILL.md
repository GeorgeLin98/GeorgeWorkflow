---
name: ide-env-bootstrap
description: 在 Windows 上为 VS Code 系 IDE 搭建全栈开发环境，支持全新搭建和中途补充。包括 IDE/CLI 安装、17 款必装工具、Java/Vue/PHP/Python 技术栈、插件安装与快捷键配置。
---

# 全栈开发环境搭建

适用于 VS Code 系 IDE（QoderCN、Trae 等）的 Java + Vue + PHP + Python 全栈开发环境配置。

## 安装前询问

开始安装前，先确认使用场景，再逐项询问用户信息，汇总后统一执行。

**执行顺序**：IDE/CLI → 技术栈环境 → 插件安装与快捷键配置 → 必装工具。每一步完成后再进行下一步。

> 安装软件时，如涉及高版本收费，不强行安装付费版，优先选择免费版或最多人用的版本。
>
> 安装到指定盘时，保持目录整齐有序（如 `D:\wechat`、`D:\mysql`），不要散落在根目录。
>
> 安装软件时不创建桌面快捷方式，但需固定到开始屏幕。CLI 类工具（如 Git）需注册到右键菜单（Windows Shell 扩展）。


### 第〇问：使用场景

| 询问项 | 说明 | 选项 |
|--------|------|------|
| 使用场景 | 全新搭建还是中途补充？ | 全新开始 / 中途加入 |

#### 选「全新开始」

按照下文第一~七问逐项询问，汇总后再统一执行。

#### 选「中途加入」

先询问用户要装什么：

| 询问项 | 说明 | 选项 |
|--------|------|------|
| 安装内容 | 装技术栈还是装软件？ | 装技术栈 / 装软件 / 都要装 |


同时询问安装盘符（如 D:），后续技术栈和软件优先安装到该盘。

然后按序号列出可选项，用户可以说"技术栈 1、4，软件 6、12"或"除了软件 8、9 都要"。

**技术栈**：
A1. Java 技术栈 — JDK + Maven/Gradle + 环境变量 + IDE 配置
A2. Vue 技术栈 — Node.js + npm 镜像 + IDE 插件
A3. PHP 技术栈 — PHP + 环境变量 + IDE 插件
A4. Python 技术栈 — Python + 环境变量 + IDE 插件
A5. IDE 通用插件与快捷键 — 含 AutoHotkey 脚本配置

**软件工具**：
B1. MySQL + DBeaver（需确认版本号）
B2. Redis + Another Redis Desktop Manager（需确认版本号）
B3. Git + Sourcetree
B4. Apifox
B5. FinalShell
B6. Notepad++
B7. Obsidian
B8. WPS
B9. 微信
B10. 办公软件 — 询问用户安装哪个（飞书 / 钉钉 / 企业微信）
B11. 7-Zip
B12. Snipaste
B13. Everything
B14. JMeter
B15. Frp
B16. Wireshark
B17. 向日葵

用户选中技术栈后，AI 按对应询问流程补问版本等信息（见第四~七问）。选中软件后直接安装，数据库类需补问版本号。选中 A5 需确认 IDE 路径和 AutoHotkey 已装。

> 中途加入模式下，AutoHotkey、CC SWITCH、Windows Terminal 按需询问并补充安装。

---

### 第一问：开发方式与 IDE

用户能使用本 skill，说明已经有一个开发入口（IDE 或 CLI）。询问用户还需要安装什么：

| 询问项 | 说明 | 选项 |
|--------|------|------|
| 还需安装什么 | 当前已有 IDE 还是 CLI？还需要装哪个？ | 装 IDE / 装 CLI / 都要装 |

- 选 **装 IDE**：用户已有 CLI，帮忙安装 IDE。询问安装哪个（QoderCN / Trae / VS Code 等）。同时安装 `AutoHotkey` + `CC SWITCH`（所有用户必装）。
- 选 **装 CLI**：用户已有 IDE，询问 IDE 名称和安装路径（后续配置插件和快捷键用）。安装 `Windows Terminal` + `AutoHotkey` + `CC SWITCH`。
- 选 **都要装**：两个都问，先装 IDE 再装 CLI。`AutoHotkey` + `CC SWITCH` 只装一次。

> 同时询问 AutoHotkey、CC SWITCH、Windows Terminal 是否已装，已装的跳过。

> IDE/CLI 是所有后续配置的基础，必须先确认好再进行技术栈配置。

### 第二问：基础信息

| 询问项 | 说明 | 示例 |
|--------|------|------|
| 安装盘符 | 开发工具优先安装到哪个盘（部分软件不支持自定义路径，不强制） | `D:` |
| 技术栈 | 需要哪些开发语言（可多选） | Java / Vue / PHP / Python |

### 第三问：必装工具

展示以下工具清单，用户无需逐个报序号，可以说"除了 X 和 Y 都要"或"只要 1、2、3"，AI 智能判断。同时询问哪些已装，已装的跳过。

**数据库 & 缓存（配套使用）**
1. MySQL + DBeaver — MySQL 常用版本：5.7 / 8.0 / 8.4（报序号+版本号，如 1 8.0）
2. Redis + Another Redis Desktop Manager — Redis 常用版本：5.0 / 6.2 / 7.0 / 7.2（报序号+版本号，如 2 7.2）

**版本控制（配套使用）**
3. Git + Sourcetree（Sourcetree 为 Git 图形化客户端）

**独立工具（逐个选）**
4. Apifox — API 调试 & 文档
5. FinalShell — SSH 终端 & 服务器管理
6. Notepad++ — 轻量文本编辑器
7. Obsidian — 笔记 & 知识管理
8. WPS — 办公套件
9. 微信
10. 办公软件 — 询问用户安装哪个（飞书 / 钉钉 / 企业微信 / 其他）
11. 7-Zip — 解压缩工具（免费开源）
12. Snipaste — 截图工具（基础版免费）
13. Everything — 文件秒搜工具（免费）
14. JMeter — 接口压力测试（免费开源）
15. Frp — 内网穿透工具（免费开源）
16. Wireshark — 网络抓包工具（免费开源）
17. 向日葵 — 远程控制工具（基础版免费）

用户回复后，AI 汇总确认安装清单，未安装的帮其安装。

### 第四问：Java 技术栈（用户选了 Java 时询问）

| 询问项 | 说明 | 示例 |
|--------|------|------|
| 项目开发 JDK 版本 | 项目实际使用的 JDK 版本 | 8 / 17 / 21 |
| 构建工具 | Maven 还是 Gradle | Maven |
| 构建工具版本 | 具体版本号 | Maven 3.6.3 |
| Maven 镜像 | 是否有自定义镜像地址？没有则留空 | 阿里云镜像 URL |

路径规划（以 D 盘为例）：
- JDK（语言服务器）：`D:\jdk21`（JDT LS 需要 JDK 17+，推荐 21）
- JDK（项目）：`D:\jdk`（按用户选择的版本）
- Maven：`D:\apache-maven-<版本>`
- Maven 本地仓库：`D:\mavenResp`（自动创建）
- 环境变量：`JAVA_HOME`、`MAVEN_HOME`、`Path` 追加 bin

### 第五问：Vue 技术栈（用户选了 Vue 时询问）

| 询问项 | 说明 | 示例 |
|--------|------|------|
| Node.js | 是否已安装？未安装则询问版本 | LTS 版本 |

路径规划：
- Node.js：`D:\nodejs`
- 环境变量：`NODE_HOME`、`Path` 追加 bin

### 第六问：PHP 技术栈（用户选了 PHP 时询问）

| 询问项 | 说明 | 示例 |
|--------|------|------|
| PHP | 是否已安装？未安装则询问版本 | 8.1 / 8.2 |

路径规划：
- PHP：`D:\php`
- 环境变量：`Path` 追加 PHP 目录

### 第七问：Python 技术栈（用户选了 Python 时询问）

| 询问项 | 说明 | 示例 |
|--------|------|------|
| Python | 是否已安装？未安装则询问版本 | 3.11 / 3.12 |

路径规划：
- Python：`D:\python`
- 环境变量：`Path` 追加 Python 目录和 Scripts

## 插件安装与快捷键配置

> **前置条件**：IDE 已安装好（或已询问用户 IDE 地址）、AutoHotkey 已安装，以下配置才能执行。

- 插件安装清单：见 [references/plugins.md](references/plugins.md)
- 快捷键与代码导航：见 [references/shortcuts.md](references/shortcuts.md)

## 环境配置

见 [references/env-config.md](references/env-config.md)。

## 完成提示

安装完成后，AI 自行验证可检查的项目（keybindings.json 内容、插件列表、JDK/Maven 配置等），然后提示用户确认：

- AutoHotkey 脚本是否生效（AHK 进程运行中，Ctrl+Alt+Click 能触发跳转）
- 快捷键是否正常工作（Ctrl+M 查引用、Ctrl+H 看类型层级）

