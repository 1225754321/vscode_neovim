-- 通用键盘映射（适用于所有环境）
local map_opts = {
    noremap = true, -- 非递归映射
    silent = true -- 静默执行，不显示命令
}

-- 通用增强导航映射
vim.keymap.set({ 'n', 'v', 'o' }, 'H', '^', {
    desc = "移动到行首第一个非空白字符"
})
vim.keymap.set({ 'n', 'v', 'o' }, 'L', '$', {
    desc = "移动到行尾"
})

-- 配置 gg 跳转到第一行第一个字符
vim.api.nvim_set_keymap('n', 'gg', 'gg0', {
    noremap = true,
    silent = true
})
vim.api.nvim_set_keymap('v', 'gg', 'gg0', {
    noremap = true,
    silent = true
})
-- 配置 G 跳转到最后一行最后一个字符
vim.api.nvim_set_keymap('n', 'G', 'G$', {
    noremap = true,
    silent = true
})
vim.api.nvim_set_keymap('v', 'G', 'G$', {
    noremap = true,
    silent = true
})
