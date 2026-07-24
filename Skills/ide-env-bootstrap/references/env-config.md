# 环境配置

## 编辑器通用配置

在 IDE 用户级 `settings.json` 中配置：

```jsonc
{
  "files.encoding": "utf8",
  "editor.formatOnSave": true,
  "files.eol": "\n"
}
```

| 配置项 | 值 | 说明 |
|--------|-----|------|
| `files.encoding` | `utf8` | 文件默认编码，配合 JAVA_TOOL_OPTIONS |
| `editor.formatOnSave` | `true` | 保存时自动格式化代码 |
| `files.eol` | `\n` | 统一换行符为 LF（Git 协作需要） |

## 前置准备

以下工具在 IDE/CLI 安装阶段一并安装，是后续配置的基础依赖：

### Windows Terminal

Windows 现代终端工具，支持多标签、GPU 加速。在装 CLI 步骤中安装。

### CC SWITCH

命令行工具切换器，配合 Windows Terminal 使用。在 IDE/CLI 安装步骤中一并安装。

### AutoHotkey

Windows 自动化脚本工具，免费开源。用于运行快捷键脚本（`Ctrl+Alt+Click` 跳转）。

- 官网下载：https://www.autohotkey.com/
- 安装时选择 v2 版本
- 在 IDE/CLI 安装步骤中一并安装

## 必装

### Git

安装后验证：`git --version`

### Sourcetree

Git 图形化客户端，配合 Git 使用。

### MySQL

安装后验证：`mysql --version`

### DBeaver

数据库管理工具，连接 MySQL 等数据库。

### Redis

安装后验证：`redis-cli --version`

### Another Redis Desktop Manager

Redis 图形化管理工具，配合 Redis 使用。

### Apifox

API 调试 & 文档工具。

### FinalShell

SSH 终端 & 服务器管理工具。

### Notepad++

轻量文本编辑器。

### Obsidian

笔记 & 知识管理工具。

### 7-Zip

解压缩工具，免费开源。

### Snipaste

截图工具，基础版免费。

### WPS

办公套件。

### 微信

即时通讯工具。

### 办公软件（飞书 / 钉钉 / 企业微信）

按用户选择的办公软件安装。

### Everything

文件秒搜工具，输入文件名即刻出结果。

### JMeter

Apache 接口压力测试工具，需安装 JDK 运行。验证：`jmeter --version`

### Frp

内网穿透工具，用于将本地服务暴露到公网。

### Wireshark

网络抓包分析工具，排查网络问题时使用。

### 向日葵

远程控制工具，基础版免费，适用于个人远程办公。

> 部分软件不支持自定义安装路径，不强制安装到用户指定盘符。

## Java 技术栈

### JDK（语言服务器）

JDT LS 需要 JDK 17+ 运行，推荐 JDK 21。安装到用户指定盘符，配置环境变量 `JAVA_HOME`。

### JDK（项目）

安装用户指定版本的 JDK，配置环境变量。在 IDE 用户级 `settings.json` 中配置：

```jsonc
{
  // 语言服务器使用的 JDK（必须 17+）
  "java.jdt.ls.java.home": "<drive>:\\jdk21",
  // 项目 JDK 版本列表，default 为项目默认版本
  "java.configuration.runtimes": [
    { "name": "JavaSE-1.8", "path": "<drive>:\\jdk", "default": true }
  ]
}
```

IDE 保存时自动整理 import：

```jsonc
{
  "java.saveActions.organizeImports": true
}
```

### 环境变量补充

| 环境变量 | 值 | 说明 |
|----------|-----|------|
| `JAVA_TOOL_OPTIONS` | `-Dfile.encoding=UTF-8` | 避免中文乱码（控制台、文件读写） |
| `MAVEN_OPTS` | `-Xms512m -Xmx2048m` | Maven 构建内存，默认太小容易 OOM |

### Maven

安装到用户指定盘符，创建本地仓库目录 `<drive>:\mavenResp`。

配置环境变量 `MAVEN_HOME`，在 IDE 用户级 `settings.json` 中配置：

```jsonc
{
  "java.configuration.maven.userSettings": "<drive>:\\apache-maven-<版本>\\conf\\settings.xml",
  "java.configuration.maven.globalSettings": "<drive>:\\apache-maven-<版本>\\conf\\settings.xml",
  "maven.executable.path": "<drive>:\\apache-maven-<版本>\\bin\\mvn.cmd"
}
```

在 `settings.xml` 中指定本地仓库路径：

```xml
<settings>
  <localRepository><drive>:\mavenResp</localRepository>
</settings>
```

> Maven 镜像地址由用户提供，若无则留空，待用户自行在 `settings.xml` 中配置。

### Gradle（用户选 Gradle 时替代 Maven）

安装到用户指定盘符，配置环境变量 `GRADLE_HOME`。

## Vue 技术栈

### Node.js

安装到用户指定盘符，配置环境变量。验证：`node --version`、`npm --version`。

配置 npm 国内镜像：

```bash
npm config set registry https://registry.npmmirror.com
```

### Vue 2 项目配置（有项目后执行）

在 Vue 2 项目根目录创建 `jsconfig.json`，让 Vetur 能解析 `@/` 路径别名实现跳转：

```json
{
  "compilerOptions": {
    "baseUrl": "./",
    "paths": { "@/*": ["src/*"] }
  },
  "exclude": ["node_modules", "dist"]
}
```

> 多项目 workspace（如多个 Vue 子项目在一个文件夹下）还需在根目录创建 `vetur.config.js`，AI 执行时检测到多项目结构再询问用户是否生成。


## PHP 技术栈

### PHP

安装到用户指定盘符，配置环境变量。验证：`php --version`。

## Python 技术栈

### Python

安装到用户指定盘符，安装时勾选 "Add to PATH"。验证：`python --version`。
