--[[
  VSCode Neovim: 任务和测试模块

  功能描述：开发任务运行、测试执行、任务配置等功能

  快捷键映射：
  | 快捷键      | 功能描述                | 模式 |
  |-------------|------------------------|------|
  | <leader>tl  | 显示任务列表            | n    |
  | <leader>tk  | 终止当前任务            | n    |
  | <leader>td  | 配置默认测试任务        | n    |
  | <leader>tr  | 运行任务                | n    |
  | <leader>tt  | 运行测试                | n    |
  | <leader>tc  | 配置任务运行器          | n    |
]]
-- 任务和测试模块：开发任务和测试相关功能
local utils = require('config.vscode.utils')
local M = {}

M.task_module = {
    -- 显示任务列表
    showTasks = function()
        utils.safe_action("workbench.action.tasks.showTasks")
    end,
    -- 终止任务
    terminateTask = function()
        utils.safe_action("workbench.action.tasks.terminate")
    end,
    -- 配置默认测试任务
    configureDefaultTestTask = function()
        utils.safe_action("workbench.action.tasks.configureDefaultTestTask")
    end,
    -- 运行任务
    runTask = function()
        utils.safe_action("workbench.action.tasks.runTask")
    end,
    -- 运行测试
    runTest = function()
        utils.safe_action("workbench.action.tasks.test")
    end,
    -- 配置任务运行器
    configureTaskRunner = function()
        utils.safe_action("workbench.action.tasks.configureTaskRunner")
    end
}
vim.keymap.set('n', '<leader>tl', M.task_module.showTasks, {
    desc = "$$:任务:管理:显示任务列表"
})
vim.keymap.set('n', '<leader>tk', M.task_module.terminateTask, {
    desc = "$$:任务:管理:终止当前任务"
})
vim.keymap.set('n', '<leader>td', M.task_module.configureDefaultTestTask, {
    desc = "$$:任务:测试:配置默认测试任务"
})
vim.keymap.set('n', '<leader>tr', M.task_module.runTask, {
    desc = "$$:任务:执行:运行任务"
})
vim.keymap.set('n', '<leader>tt', M.task_module.runTest, {
    desc = "$$:任务:测试:运行测试"
})
vim.keymap.set('n', '<leader>tc', M.task_module.configureTaskRunner, {
    desc = "$$:任务:配置:配置任务运行器"
})

return M
