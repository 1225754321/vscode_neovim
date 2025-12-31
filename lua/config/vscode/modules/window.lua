--[[
  VSCode Neovim: 窗口管理模块

  功能描述：编辑器布局、标签页管理、窗口控制等窗口相关操作

  快捷键映射 - 编辑器布局：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | <leader>\|  | 垂直分割            | n    |
  | <leader>-   | 水平分割            | n    |
  | <leader>wg  | 关闭编辑器组        | n    |
  | <leader>w]  | 下一个编辑器组      | n    |
  | <leader>w[  | 上一个编辑器组      | n    |
  | <leader>wL  | 切换编辑器布局      | n    |

  快捷键映射 - 导航：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | gf          | 向前导航            | n    |
  | gb          | 向后导航            | n    |

  快捷键映射 - 标签页：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | <leader>wc  | 关闭当前标签页      | n    |
  | <leader>wa  | 关闭所有标签页      | n    |
  | <leader>wo  | 关闭其他标签页      | n    |
  | <leader>wl  | 关闭左侧标签页      | n    |
  | <leader>wr  | 关闭右侧标签页      | n    |
  | <leader>wn  | 新建标签页          | n    |
  | <C-l>       | 下一个标签页        | n    |
  | <C-h>       | 上一个标签页        | n    |

  快捷键映射 - 窗口：
  | 快捷键      | 功能描述            | 模式 |
  |-------------|---------------------|------|
  | <leader>wN  | 新建窗口            | n    |
  | <leader>wC  | 关闭窗口            | n    |
  | <leader>ww  | 下一个窗口          | n    |
  | <leader>wW  | 上一个窗口          | n    |
]]
-- 页面控制模块
local utils = require('config.vscode.utils')
local M = {}

-- 窗口管理模块：编辑器窗口分割和控制
-- 编辑器布局
M.layout = {
    -- 分割编辑器（水平）
    splitHorizontal = function()
        utils.safe_action("workbench.action.splitEditor")
    end,

    -- 分割编辑器（垂直）
    splitVertical = function()
        utils.safe_action("workbench.action.splitEditorOrthogonal")
    end,

    -- 关闭编辑器组
    closeGroup = function()
        utils.safe_action("workbench.action.closeEditorsInGroup")
    end,

    -- 聚焦到下一个编辑器组
    nextGroup = function()
        utils.safe_action("workbench.action.focusNextGroup")
    end,

    -- 聚焦到上一个编辑器组
    prevGroup = function()
        utils.safe_action("workbench.action.focusPreviousGroup")
    end,

    -- 切换编辑器组布局（垂直/水平）
    toggleLayout = function()
        utils.safe_action("workbench.action.toggleEditorGroupLayout")
    end
}
vim.keymap.set('n', '<leader>|', M.layout.splitVertical, {
    desc = "$$:窗口:布局:垂直分割"
})
vim.keymap.set('n', '<leader>-', M.layout.splitHorizontal, {
    desc = "$$:窗口:布局:水平分割"
})
vim.keymap.set('n', '<leader>wg', M.layout.closeGroup, {
    desc = "$$:窗口:布局:关闭编辑器组"
})
vim.keymap.set('n', '<leader>w]', M.layout.nextGroup, {
    desc = "$$:窗口:布局:下一个编辑器组"
})
vim.keymap.set('n', '<leader>w[', M.layout.prevGroup, {
    desc = "$$:窗口:布局:上一个编辑器组"
})
vim.keymap.set('n', '<leader>wL', M.layout.toggleLayout, {
    desc = "$$:窗口:布局:切换编辑器布局"
})

-- 导航快捷键
-- 导航模块：在 VSCode 中导航历史记录
M.navigator_module = {
    -- 向前导航（类似于浏览器前进）
    forward = function()
        utils.safe_action("workbench.action.navigateForward")
    end,
    -- 向后导航（类似于浏览器后退）
    backward = function()
        utils.safe_action("workbench.action.navigateBack")
    end
}
vim.keymap.set('n', 'gf', M.navigator_module.forward, {
    desc = "$$:窗口:导航:向前导航"
})
vim.keymap.set('n', 'gb', M.navigator_module.backward, {
    desc = "$$:窗口:导航:向后导航"
})

-- 标签页管理快捷键
-- 标签页管理模块：控制 VSCode 编辑器标签页
M.tab = {
    -- 关闭当前标签页
    closeCurrent = function()
        utils.safe_action("workbench.action.closeActiveEditor")
    end,

    -- 关闭所有标签页
    closeAll = function()
        utils.safe_action("workbench.action.closeAllEditors")
    end,

    -- 关闭其他标签页
    closeOthers = function()
        utils.safe_action("workbench.action.closeOtherEditors")
    end,

    -- 关闭右侧标签页
    closeRight = function()
        utils.safe_action("workbench.action.closeEditorsToTheRight")
    end,

    -- 关闭左侧标签页
    closeLeft = function()
        utils.safe_action("workbench.action.closeEditorsToTheLeft")
    end,

    -- 新建标签页
    new = function()
        utils.safe_action("workbench.action.files.newUntitledFile")
    end,

    -- 下一个标签页
    next = function()
        utils.safe_action("workbench.action.nextEditor")
    end,

    -- 上一个标签页
    prev = function()
        utils.safe_action("workbench.action.previousEditor")
    end,

    -- 移动标签页到新窗口
    moveToNewWindow = function()
        utils.safe_action("workbench.action.moveEditorToNewWindow")
    end
}
vim.keymap.set('n', '<leader>wc', M.tab.closeCurrent, {
    desc = "$$:窗口:标签页:关闭当前标签页"
})
vim.keymap.set('n', '<leader>wa', M.tab.closeAll, {
    desc = "$$:窗口:标签页:关闭所有标签页"
})
vim.keymap.set('n', '<leader>wo', M.tab.closeOthers, {
    desc = "$$:窗口:标签页:关闭其他标签页"
})
vim.keymap.set('n', '<leader>wl', M.tab.closeLeft, {
    desc = "$$:窗口:标签页:关闭左侧标签页"
})
vim.keymap.set('n', '<leader>wr', M.tab.closeRight, {
    desc = "$$:窗口:标签页:关闭右侧标签页"
})
vim.keymap.set('n', '<leader>wn', M.tab.new, {
    desc = "$$:窗口:标签页:新建标签页"
})
vim.keymap.set('n', '<C-l>', M.tab.next, {
    desc = "$$:窗口:标签页:下一个标签页"
})
vim.keymap.set('n', '<C-h>', M.tab.prev, {
    desc = "$$:窗口:标签页:上一个标签页"
})

-- 窗口管理
M.window = {
    -- 新建窗口
    new = function()
        utils.safe_action("workbench.action.newWindow")
    end,

    -- 关闭窗口
    close = function()
        utils.safe_action("workbench.action.closeWindow")
    end,

    -- 切换到下一个窗口
    next = function()
        utils.safe_action("workbench.action.nextWindow")
    end,

    -- 切换到上一个窗口
    prev = function()
        utils.safe_action("workbench.action.previousWindow")
    end
}
-- 窗口管理相关映射
vim.keymap.set('n', '<leader>wN', M.window.new, {
    desc = "$$:窗口:管理:新建窗口"
})
vim.keymap.set('n', '<leader>wC', M.window.close, {
    desc = "$$:窗口:管理:关闭窗口"
})
vim.keymap.set('n', '<leader>ww', M.window.next, {
    desc = "$$:窗口:管理:下一个窗口"
})
vim.keymap.set('n', '<leader>wW', M.window.prev, {
    desc = "$$:窗口:管理:上一个窗口"
})

return M
