--[[
  VSCode Neovim: 面板控制模块

  功能描述：侧边栏、底部面板、视图模式、快速访问等 VSCode UI 控制

  快捷键映射 - 侧边栏：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | <leader>bb  | 切换侧边栏          | n    |
  | <leader>bf  | 聚焦侧边栏          | n    |
  | <leader>be  | 打开资源管理器      | n    |
  | <leader>bs  | 打开搜索            | n    |
  | <leader>bg  | 打开源代码管理      | n    |
  | <leader>bx  | 打开扩展            | n    |
  | <leader>bc  | 打开Cline面板       | n    |
  | <leader>bC  | 打开Claude Code面板 | n    |
  | <leader>bB  | 切换辅助侧边栏      | n    |

  快捷键映射 - 底部面板：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | <leader>pp  | 切换面板            | n    |
  | <leader>pt  | 聚焦终端            | n    |
  | <leader>pT  | 新建终端            | n    |
  | <leader>p\  | 切换终端            | n    |
  | <leader>po  | 打开输出面板        | n    |
  | <leader>pm  | 打开问题面板        | n    |
  | <leader>pd  | 打开调试控制台      | n    |

  快捷键映射 - 视图模式：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | <leader>vf  | 切换全屏            | n    |
  | <leader>vz  | 切换禅模式          | n    |
  | <leader>vc  | 切换居中布局        | n    |
  | <leader>vb  | 切换面包屑          | n    |
  | <leader>vm  | 切换缩略图          | n    |

  快捷键映射 - 快速访问：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | <leader>qc  | 命令面板            | n    |
  | <leader>qf  | 快速打开            | n    |
  | <leader>qs  | 打开设置            | n    |
  | <leader>qk  | 键盘快捷键          | n    |
  | <leader>qp  | Markdown预览        | n    |
  | <leader>qP  | Markdown预览(侧边)  | n    |
  | <leader>qr  | 重启Neovim          | n    |
]]
-- VSCode UI 控制模块
local utils = require('config.vscode.utils')
local M = {}

-- 侧边栏控制
M.sidebar = {
    -- 切换侧边栏显示/隐藏
    toggle = function()
        utils.safe_action("workbench.action.toggleSidebarVisibility")
    end,

    -- 聚焦到侧边栏
    focus = function()
        utils.safe_action("workbench.action.focusSideBar")
    end,

    -- 切换到资源管理器
    explorer = function()
        utils.safe_action("workbench.view.explorer")
    end,

    -- 切换到搜索
    search = function()
        utils.safe_action("workbench.view.search")
    end,

    -- 切换到源代码管理
    sourceControl = function()
        utils.safe_action("workbench.view.scm")
    end,

    -- 切换到扩展
    extensions = function()
        utils.safe_action("workbench.view.extensions")
    end,

    -- 切换到Cline面板
    cline = function()
        utils.safe_action("claude-dev.SidebarProvider.focus")
    end,

    -- 切换到Claude Code面板
    claudecode = function()
        utils.safe_action("claude-vscode.terminal.open")
    end,

    -- 切换辅助侧边栏（面板）
    secondaryToggle = function()
        utils.safe_action("workbench.action.toggleAuxiliaryBar")
    end
}
-- 侧边栏相关映射
vim.keymap.set('n', '<leader>bb', M.sidebar.toggle, {
    desc = "$$:面板:侧边栏:切换侧边栏"
})
vim.keymap.set('n', '<leader>bf', M.sidebar.focus, {
    desc = "$$:面板:侧边栏:聚焦侧边栏"
})
vim.keymap.set('n', '<leader>be', M.sidebar.explorer, {
    desc = "$$:面板:侧边栏:打开资源管理器"
})
vim.keymap.set('n', '<leader>bs', M.sidebar.search, {
    desc = "$$:面板:侧边栏:打开搜索"
})
vim.keymap.set('n', '<leader>bg', M.sidebar.sourceControl, {
    desc = "$$:面板:侧边栏:打开源代码管理"
})
vim.keymap.set('n', '<leader>bx', M.sidebar.extensions, {
    desc = "$$:面板:侧边栏:打开扩展"
})
vim.keymap.set('n', '<leader>bc', M.sidebar.cline, {
    desc = "$$:面板:侧边栏:打开Cline面板"
})
vim.keymap.set('n', '<leader>bC', M.sidebar.claudecode, {
    desc = "$$:面板:侧边栏:打开Claude Code面板"
})
vim.keymap.set('n', '<leader>bB', M.sidebar.secondaryToggle, {
    desc = "$$:面板:侧边栏:切换辅助侧边栏"
})

-- 面板相关映射
-- 面板控制（底部面板）
M.panel = {
    -- 切换面板显示/隐藏
    toggle = function()
        utils.safe_action("workbench.action.togglePanel")
    end,

    -- 聚焦到终端
    terminal = function()
        utils.safe_action("workbench.action.terminal.focus")
    end,

    -- 新建终端
    newTerminal = function()
        utils.safe_action("workbench.action.terminal.new")
    end,

    -- 切换终端
    toggleTerminal = function()
        utils.safe_action("workbench.action.terminal.toggleTerminal")
    end,

    -- 聚焦到输出面板
    output = function()
        utils.safe_action("workbench.action.output.toggleOutput")
    end,

    -- 聚焦到问题面板
    problems = function()
        utils.safe_action("workbench.actions.view.problems")
    end,

    -- 聚焦到调试控制台
    debugConsole = function()
        utils.safe_action("workbench.debug.action.toggleRepl")
    end
}
vim.keymap.set('n', '<leader>pp', M.panel.toggle, {
    desc = "$$:面板:底部:切换面板"
})
vim.keymap.set('n', '<leader>pt', M.panel.terminal, {
    desc = "$$:面板:终端:聚焦终端"
})
vim.keymap.set('n', '<leader>pT', M.panel.newTerminal, {
    desc = "$$:面板:终端:新建终端"
})
vim.keymap.set('n', '<leader>p\\', M.panel.toggleTerminal, {
    desc = "$$:面板:终端:切换终端"
})
vim.keymap.set('n', '<leader>po', M.panel.output, {
    desc = "$$:面板:底部:打开输出面板"
})
vim.keymap.set('n', '<leader>pm', M.panel.problems, {
    desc = "$$:面板:底部:打开问题面板"
})
vim.keymap.set('n', '<leader>pd', M.panel.debugConsole, {
    desc = "$$:面板:底部:打开调试控制台"
})

-- 视图模式相关映射
-- 视图模式
M.view = {
    -- 切换全屏
    toggleFullscreen = function()
        utils.safe_action("workbench.action.toggleFullScreen")
    end,

    -- 切换禅模式
    toggleZenMode = function()
        utils.safe_action("workbench.action.toggleZenMode")
    end,

    -- 切换居中布局
    toggleCenteredLayout = function()
        utils.safe_action("workbench.action.toggleCenteredLayout")
    end,

    -- 切换面包屑导航
    toggleBreadcrumbs = function()
        utils.safe_action("breadcrumbs.toggle")
    end,

    -- 切换缩略图
    toggleMinimap = function()
        utils.safe_action("editor.action.toggleMinimap")
    end
}
vim.keymap.set('n', '<leader>vf', M.view.toggleFullscreen, {
    desc = "$$:视图:显示:切换全屏"
})
vim.keymap.set('n', '<leader>vz', M.view.toggleZenMode, {
    desc = "$$:视图:显示:切换禅模式"
})
vim.keymap.set('n', '<leader>vc', M.view.toggleCenteredLayout, {
    desc = "$$:视图:布局:切换居中布局"
})
vim.keymap.set('n', '<leader>vb', M.view.toggleBreadcrumbs, {
    desc = "$$:视图:元素:切换面包屑"
})
vim.keymap.set('n', '<leader>vm', M.view.toggleMinimap, {
    desc = "$$:视图:元素:切换缩略图"
})

-- 快速访问
M.quickAccess = {
    -- 命令面板
    commandPalette = function()
        utils.safe_action("workbench.action.showCommands")
    end,

    -- 快速打开文件
    quickOpen = function()
        utils.safe_action("workbench.action.quickOpen")
    end,

    -- 打开设置
    settings = function()
        utils.safe_action("workbench.action.openSettings")
    end,

    -- 打开键盘快捷键
    keybindings = function()
        utils.safe_action("workbench.action.openGlobalKeybindings")
    end,

    -- Markdown预览（当前侧）
    markdownPreview = function()
        utils.safe_action("markdown.showPreview")
    end,

    -- Markdown预览（右侧）
    markdownPreviewSide = function()
        utils.safe_action("markdown.showPreviewToSide")
    end,

    -- 重启Neovim扩展
    restartNeovim = function()
        utils.safe_action("vscode-neovim.restart")
    end
}
-- 快速访问相关映射
vim.keymap.set('n', '<leader>qc', M.quickAccess.commandPalette, {
    desc = "$$:快速:访问:命令面板"
})
vim.keymap.set('n', '<leader>qf', M.quickAccess.quickOpen, {
    desc = "$$:快速:访问:快速打开"
})
vim.keymap.set('n', '<leader>qs', M.quickAccess.settings, {
    desc = "$$:快速:访问:打开设置"
})
vim.keymap.set('n', '<leader>qk', M.quickAccess.keybindings, {
    desc = "$$:快速:访问:键盘快捷键"
})
vim.keymap.set('n', '<leader>qp', M.quickAccess.markdownPreview, {
    desc = "$$:快速:预览:Markdown预览"
})
vim.keymap.set('n', '<leader>qP', M.quickAccess.markdownPreviewSide, {
    desc = "$$:快速:预览:Markdown预览(侧边)"
})
vim.keymap.set('n', '<leader>qr', M.quickAccess.restartNeovim, {
    desc = "$$:快速:操作:重启Neovim"
})

return M
