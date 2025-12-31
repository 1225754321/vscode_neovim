--[[
  VSCode Neovim: 工具函数模块

  功能描述：提供通用的工具函数，如错误处理、安全执行等
]]

local vscode = require('vscode')
local M = {}

--[[
  安全执行 VSCode 动作，带有错误处理

  @param action_name string VSCode 动作名称
  @param silent boolean 是否静默执行（失败时不显示错误提示）
  @return boolean success 是否执行成功
  @return any result 执行结果（如果成功）
]]
function M.safe_action(action_name, silent)
    local success, result = pcall(function()
        return vscode.action(action_name)
    end)
    
    if not success and not silent then
        vim.notify(string.format("VSCode 动作执行失败: %s", action_name), vim.log.levels.ERROR)
    end
    
    return success, result
end

--[[
  安全执行 VSCode 动作并自动保存文件

  @param action_name string VSCode 动作名称
  @param silent boolean 是否静默执行
  @return boolean success 是否执行成功
]]
function M.safe_action_with_save(action_name, silent)
    local success, result = M.safe_action(action_name, silent)
    if success then
        M.safe_action("workbench.action.files.save", true)
    end
    return success, result
end

return M
