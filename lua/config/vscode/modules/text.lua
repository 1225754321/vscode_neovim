--[[
  VSCode Neovim: 文本编辑模块

  功能描述：文本缩进、多光标操作、Markdown 粘贴等文本编辑功能

  快捷键映射：
  | 快捷键     | 功能描述              | 模式     |
  |------------|----------------------|----------|
  | >          | 增加选中行缩进        | v        |
  | <          | 减少选中行缩进        | v        |
  | p          | 粘贴后保存            | n        |
  | <leader>mp | Markdown 智能粘贴    | n        |
  | <C-d>      | 向下添加光标选择      | n,x,i    |
  | <C-u>      | 向上添加光标选择      | n,x,i    |
]] -- 视觉模式模块：处理文本选中时的操作
local vscode = require('vscode')
local utils = require('config.vscode.utils')
local M = {}

M.visual_module = {
    -- 增加选中行缩进（向右缩进）
    indentLines = function()
        utils.safe_action("editor.action.indentLines")
    end,
    -- 减少选中行缩进（向左缩进）
    outdentLines = function()
        utils.safe_action("editor.action.outdentLines")
    end,
    -- Markdown 智能粘贴（需要 Markdown 扩展）
    markdownPaste = function()
        utils.safe_action("markdown.extension.editing.paste")
    end,
    -- 粘贴后自动保存
    pasteAndSave = function()
        vim.api.nvim_feedkeys('p', 'n', false)
        utils.safe_action("workbench.action.files.save")
    end
}

vim.keymap.set('n', 'p', M.visual_module.pasteAndSave, {
    desc = "$$:文本:编辑:粘贴后保存"
})
vim.keymap.set('v', '>', M.visual_module.indentLines, {
    desc = "$$:文本:编辑:增加选中行缩进"
})
vim.keymap.set('v', '<', M.visual_module.outdentLines, {
    desc = "$$:文本:编辑:减少选中行缩进"
})
vim.keymap.set('n', '<leader>mp', M.visual_module.markdownPaste, {
    desc = "$$:文本:Markdown:智能粘贴"
})

-- 多光标模式操作 c+d向下选取光标 , c+u向上选取光标
vim.keymap.set({"n", "x", "i"}, "<C-d>", function()
    vscode.with_insert(function()
        utils.safe_action("editor.action.addSelectionToNextFindMatch")
    end)
end, {
    desc = "$$:文本:多光标:向下添加光标"
})
vim.keymap.set({"n", "x", "i"}, "<C-u>", function()
    vscode.with_insert(function()
        utils.safe_action("editor.action.addSelectionToPreviousFindMatch")
    end)
end, {
    desc = "$$:文本:多光标:向上添加光标"
})

-- Jump 快速跳转功能
vim.keymap.set('n', '<leader><leader>s', function()
    utils.safe_action("jump-extension.jump-to-the-end-of-a-word")
end, {
    desc = "$$:文本:导航:Jump快速跳转"
})

-- 搜索光标下的单词（使用 Vim 原生搜索）
-- * 搜索光标下的单词，n 下一个，N 上一个
-- 可直接使用 Vim 原生的 *、n、N，这里提供 leader 快捷键作为替代
M.search = {
    -- 搜索光标下的单词（模拟 * 键）
    searchWordUnderCursor = function()
        vim.api.nvim_feedkeys('*', 'n', false)
    end
}

vim.keymap.set('n', '<leader>sw', M.search.searchWordUnderCursor, {
    desc = "$$:文本:搜索:搜索光标下的单词"
})

return M
