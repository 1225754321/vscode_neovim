--[[
  VSCode Neovim: 主入口文件

  功能描述：加载所有 VSCode Neovim 快捷键配置模块

  模块加载：
  | 模块              | 说明                |
  |-------------------|---------------------|
  | code.lua          | 代码相关操作        |
  | file.lua          | 文件操作            |
  | text.lua          | 文本编辑操作        |
  | window.lua        | 窗口管理            |
  | task.lua          | 任务和测试          |
  | panel.lua         | 面板控制            |
  | vscode_whichkey   | 快捷键提示工具      |
  | check_keymap_dup  | 快捷键重复检测      |
]]

-- 前置设置
require('config.vscode.pre')

-- code相关快捷键
require('config.vscode.modules.code')
-- 文件相关快捷键
require('config.vscode.modules.file')
-- 文本相关快捷键
require('config.vscode.modules.text')
-- 编辑窗口相关快捷键
require('config.vscode.modules.window')
-- vscode脚本相关快捷键
require('config.vscode.modules.task')
-- vscode功能面板控制快捷键
require('config.vscode.modules.panel')

-- 注册提示命令快捷键脚本
require('config.vscode.script.vscode_whichkey')
require('config.vscode.script.check_keymap_duplicates')
