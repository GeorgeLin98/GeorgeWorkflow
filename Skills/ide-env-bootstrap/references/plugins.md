# 插件安装清单

> **`<cli>` 占位符说明**：根据实际 IDE 替换，如 QoderCN 用 `qoder-cn`，Trae 用 `trae`，VS Code 用 `code`。

> **安装前询问用户需要哪些技术栈**，按需求安装对应模块。

## 必装 - 通用（6 个）

**IDE 体验（3 个）**

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `k--kato.intellij-idea-keybindings` | IDEA 快捷键映射 | `<cli> --install-extension k--kato.intellij-idea-keybindings` |
| `oleksandrhavrysh.vscode-intellij-theme` | IDEA 主题 | `<cli> --install-extension oleksandrhavrysh.vscode-intellij-theme` |
| `chadalen.vscode-jetbrains-icon-theme` | JetBrains 图标 | `<cli> --install-extension chadalen.vscode-jetbrains-icon-theme` |

**工具（2 个）**

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `alefragnani.project-manager` | 项目快速切换 | `<cli> --install-extension alefragnani.project-manager` |
| `waderyan.gitblame` | 行内 Git Blame | `<cli> --install-extension waderyan.gitblame` |

**代码质量（1 个）**

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `sonarsource.sonarlint-vscode` | 全语言代码质量 + 安全漏洞 | `<cli> --install-extension sonarsource.sonarlint-vscode` |

## Java 开发（13 个）

**集合包 1 - Java Extension Pack**（安装 1 个，自动带入 5 个子组件）

| 插件 ID | 角色 | 安装命令 |
|---------|------|----------|
| `vscjava.vscode-java-pack` | 集合包入口 | `<cli> --install-extension vscjava.vscode-java-pack` |
| `redhat.java` | └ Java 语言支持 | 自动安装 |
| `vscjava.vscode-java-debug` | └ 调试器 | 自动安装 |
| `vscjava.vscode-java-dependency` | └ 依赖管理 | 自动安装 |
| `vscjava.vscode-java-test` | └ 测试运行 | 自动安装 |
| `vscjava.vscode-maven` | └ Maven 支持 | 自动安装 |

**集合包 2 - Spring Boot Extension Pack**（安装 1 个，自动带入 2 个子组件）

| 插件 ID | 角色 | 安装命令 |
|---------|------|----------|
| `vmware.vscode-boot-dev-pack` | 集合包入口 | `<cli> --install-extension vmware.vscode-boot-dev-pack` |
| `vmware.vscode-spring-boot` | └ Spring Boot 语言支持 | 自动安装 |
| `vscjava.vscode-spring-boot-dashboard` | └ Spring Boot 仪表盘 | 自动安装 |

**独立安装（5 个）**

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `vscjava.vscode-spring-initializr` | Spring Initializr | `<cli> --install-extension vscjava.vscode-spring-initializr` |
| `vscjava.vscode-gradle` | Gradle 构建支持 | `<cli> --install-extension vscjava.vscode-gradle` |
| `vscjava.vscode-lombok` | Lombok 注解支持 | `<cli> --install-extension vscjava.vscode-lombok` |
| `yangbaopan.vscode-java-ibatisx` | MyBatis 映射导航 | `<cli> --install-extension yangbaopan.vscode-java-ibatisx` |
| `hendiaome.vscode-maven-helper` | Maven 依赖分析 | `<cli> --install-extension hendiaome.vscode-maven-helper` |

## Vue 开发（5 个）

> Vue 2 和 Vue 3 插件都安装，IDE 会自动选用对应语言服务。

### Vue 3（Volar，3 个）

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `vue.volar` | Vue 3 官方语言支持 | `<cli> --install-extension vue.volar` |
| `dbaeumer.vscode-eslint` | JS/Vue 代码质量检查 | `<cli> --install-extension dbaeumer.vscode-eslint` |
| `esbenp.prettier-vscode` | 代码格式化 | `<cli> --install-extension esbenp.prettier-vscode` |

### Vue 2（Vetur，2 个）

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `octref.vetur` | Vue 2 语言支持（模板高亮、`@/` 跳转、格式化） | `<cli> --install-extension octref.vetur` |
| `dbaeumer.vscode-eslint` | JS/Vue 代码质量检查 | 已在 Vue 3 安装，无需重复 |

## PHP 开发（2 个）

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `bmewburn.vscode-intelephense-client` | PHP 语言支持 | `<cli> --install-extension bmewburn.vscode-intelephense-client` |
| `xdebug.php-debug` | PHP 调试（需本地装 Xdebug） | `<cli> --install-extension xdebug.php-debug` |

## Python 开发（预装则跳过）

部分 IDE 已预装 Python 插件，安装前先检查是否已存在，已存在则跳过。

| 插件 ID | 说明 | 安装命令 |
|---------|------|----------|
| `ms-python.python` | Python 核心集合插件（自动附带 debugpy、autopep8 等） | `<cli> --install-extension ms-python.python` |

> 检查方法：运行 `<cli> --list-extensions`，如已有 `ms-python.python`、`ms-python.debugpy`、`ms-python.autopep8` 等，则无需重复安装。
