--[[
  VSCode Neovim: 文件操作模块

  功能描述：文件打开、保存、最近文件等文件相关操作

  快捷键映射：
  | 快捷键      | 功能描述          | 模式 |
  |-------------|-------------------|------|
  | <leader>fo  | 快速打开文件      | n    |
  | <leader>fs  | 保存当前文件      | n    |
  | <leader>fr  | 打开最近文件      | n    |
]]
-- 文件操作模块：文件和编辑器管理
local utils = require('config.vscode.utils')
local M = {}

M.file_module = {
    -- 快速打开文件/命令
    quickOpen = function()
        utils.safe_action("workbench.action.quickOpen")
    end,
    -- 保存文件
    saveFile = function()
        utils.safe_action("workbench.action.files.save")
    end,
    -- 打开最近文件
    openRecent = function()
        utils.safe_action("workbench.action.openRecent")
    end
}
vim.keymap.set('n', '<leader>fo', M.file_module.quickOpen, {
    desc = "$$:文件:操作:快速打开文件"
})
vim.keymap.set('n', '<leader>fs', M.file_module.saveFile, {
    desc = "$$:文件:操作:保存当前文件"
})
vim.keymap.set('n', '<leader>fr', M.file_module.openRecent, {
    desc = "$$:文件:操作:打开最近文件"
})

return M
