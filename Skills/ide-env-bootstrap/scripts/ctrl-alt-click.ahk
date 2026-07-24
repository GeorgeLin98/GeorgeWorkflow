#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================
; Ctrl+Alt+Left Click -> Go to Implementation
; 适用于所有 VS Code 系 IDE（QoderCN、Trae、VS Code 等）
;
; 原理：VS Code 不支持在 keybindings.json 中绑定鼠标组合键，
;       因此通过 AutoHotkey 在 Windows 层拦截并转换。
;
; 使用方法：
;   1. 修改下方 targetExes 列表，添加你使用的 IDE 进程名
;   2. 用 AutoHotkey v2 运行本脚本
;   3. 在 IDE 中将 Ctrl+Alt+B 绑定到 editor.action.goToImplementation
; ============================================================

; --- 配置区：添加你的 IDE 进程名 ---
global targetExes := ["QoderCN.exe", "qoder-cn.exe", "Trae.exe", "Code.exe"]

; --- 构建 #HotIf 条件 ---
#HotIf isActiveIDE()
^!LButton::
{
    ; 1. 释放修饰键，发送普通点击放置光标
    SendEvent "{Ctrl up}{Alt up}{LButton}"
    Sleep 60
    ; 2. 发送 Ctrl+Alt+B（IDE 中绑定到 Go to Implementation）
    SendEvent "^!b"
}
#HotIf

; --- 判断当前活动窗口是否为目标 IDE ---
isActiveIDE() {
    for exe in targetExes {
        if WinActive("ahk_exe " . exe)
            return true
    }
    return false
}
