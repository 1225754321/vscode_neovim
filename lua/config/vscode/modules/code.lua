--[[
  VSCode Neovim: 代码操作模块

  功能描述：代码折叠、LSP 辅助、代码建议、重构等代码相关操作

  快捷键映射：
  | 快捷键     | 功能描述              | 模式 |
  |------------|----------------------|------|
  | zR         | 展开所有折叠          | n    |
  | zM         | 折叠所有代码          | n    |
  | zo         | 展开当前折叠          | n    |
  | zc         | 折叠当前代码块        | n    |
  | K          | 显示悬停信息          | n    |
  | <leader>cf | 格式化文档            | n    |
  | <leader>cn | 重命名符号            | n    |
  | <leader>cr | 重构                  | n,x  |
  | <leader>cl | 快速修复              | n    |
  | g[         | 跳转到上一个问题      | n    |
  | g]         | 跳转到下一个问题      | n    |
  | <leader>ch | 显示悬停信息          | n    |
  | <leader>cj | 触发参数提示          | n    |
  | <leader>ck | 触发代码建议          | n    |
  | <C-j>      | 选择下一个建议        | n    |
  | <C-k>      | 选择上一个建议        | n    |
]]
-- 代码折叠快捷键（保持与 Vim 一致的操作习惯）
-- 代码折叠模块：将 Vim 折叠命令映射到 VSCode 原生折叠功能
local vscode = require('vscode')
local utils = require('config.vscode.utils')
local M = {}

M.fold_module = {
    -- 展开所有折叠
    unfoldAll = function()
        utils.safe_action("editor.unfoldAll")
    end,
    -- 折叠所有代码
    foldAll = function()
        utils.safe_action("editor.foldAll")
    end,
    -- 折叠当前代码块
    fold = function()
        utils.safe_action("editor.fold")
    end,
    -- 展开当前代码块
    unfold = function()
        utils.safe_action("editor.unfold")
    end
}
vim.keymap.set('n', 'zR', M.fold_module.unfoldAll, {
    desc = "$$:代码:折叠:展开所有折叠"
})
vim.keymap.set('n', 'zM', M.fold_module.foldAll, {
    desc = "$$:代码:折叠:折叠所有代码"
})
vim.keymap.set('n', 'zo', M.fold_module.unfold, {
    desc = "$$:代码:折叠:展开当前折叠"
})
vim.keymap.set('n', 'zc', M.fold_module.fold, {
    desc = "$$:代码:折叠:折叠当前代码块"
})

-- 重构模块：代码重构相关功能
M.code_reader_module = {
    -- 显示快速信息（悬停提示）
    quickInfo = function()
        utils.safe_action("editor.action.showHover")
    end,
    -- 格式化文档
    formatDocument = function()
        utils.safe_action_with_save("editor.action.formatDocument")
    end,
    -- 重命名符号（跨文件重命名）
    rename = function()
        utils.safe_action_with_save("editor.action.rename")
    end,
    -- 快速修复
    quickFix = function()
        utils.safe_action("editor.action.quickFix")
    end

}
vim.keymap.set('n', 'K', M.code_reader_module.quickInfo, {
    desc = "$$:代码:辅助:显示悬停信息"
})
vim.keymap.set('n', '<leader>cf', M.code_reader_module.formatDocument, {
    desc = "$$:代码:格式化:格式化文档"
})
vim.keymap.set('n', '<leader>cn', M.code_reader_module.rename, {
    desc = "$$:代码:重构:重命名符号"
})
vim.keymap.set('n', '<leader>cl', M.code_reader_module.quickFix, {
    desc = "$$:代码:修复:快速修复"
})

-- 问题和错误导航模块：代码问题定位
M.problem_module = {
    -- 跳转到上一个问题/错误
    prevProblem = function()
        utils.safe_action("editor.action.marker.prevInFiles")
    end,
    -- 跳转到下一个问题/错误
    nextProblem = function()
        utils.safe_action("editor.action.marker.nextInFiles")
    end
}
vim.keymap.set('n', 'g[', M.problem_module.prevProblem, {
    desc = "$$:代码:导航:跳转到上一个问题"
})
vim.keymap.set('n', 'g]', M.problem_module.nextProblem, {
    desc = "$$:代码:导航:跳转到下一个问题"
})

-- 代码编辑辅助模块：代码理解相关功能
M.code_assist_module = {
    -- 显示悬停信息
    showHover = function()
        utils.safe_action("editor.action.showHover")
    end,
    -- 触发参数提示
    triggerParameterHints = function()
        utils.safe_action("editor.action.triggerParameterHints")
    end,
    -- 触发代码建议
    triggerSuggest = function()
        utils.safe_action("editor.action.triggerSuggest")
    end,
    -- 选择下一个建议
    selectNextSuggestion = function()
        utils.safe_action("selectNextSuggestion")
    end,
    -- 选择上一个建议
    selectPrevSuggestion = function()
        utils.safe_action("selectPrevSuggestion")
    end
}
vim.keymap.set('n', '<leader>ch', M.code_assist_module.showHover, {
    desc = "$$:代码:辅助:显示悬停信息"
})
vim.keymap.set('n', '<leader>cj', M.code_assist_module.triggerParameterHints, {
    desc = "$$:代码:辅助:触发参数提示"
})
vim.keymap.set('n', '<leader>ck', M.code_assist_module.triggerSuggest, {
    desc = "$$:代码:辅助:触发代码建议"
})
vim.keymap.set('n', '<C-j>', M.code_assist_module.selectNextSuggestion, {
    desc = "$$:代码:辅助:选择下一个建议"
})
vim.keymap.set('n', '<C-k>', M.code_assist_module.selectPrevSuggestion, {
    desc = "$$:代码:辅助:选择上一个建议"
})

-- 重构
vim.keymap.set({"n", "x"}, "<leader>cr", function()
    vscode.with_insert(function()
        utils.safe_action("editor.action.refactor")
    end)
end, {
    desc = "$$:代码:重构:v模式下选择代码进行重构"
})

return M
