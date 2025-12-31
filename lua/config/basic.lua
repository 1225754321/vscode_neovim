-- 基础编辑器配置

-- Vim 编辑器选项配置
vim.opt.clipboard = 'unnamedplus'   -- 使用系统剪贴板，实现跨编辑器复制粘贴
vim.opt.completeopt = {'menu', 'menuone', 'noselect'} -- 自动补全行为设置
vim.opt.mouse = 'a'                 -- 允许在 Neovim 中使用鼠标

-- 搜索相关设置
vim.opt.incsearch = true            -- 增量搜索：输入时实时高亮匹配
vim.opt.hlsearch = true             -- 高亮显示所有匹配项
vim.opt.ignorecase = true           -- 搜索时默认忽略大小写
vim.opt.smartcase = true            -- 智能大小写：包含大写时切换为区分大小写

-- Tab 和缩进设置（主要针对 Python 开发）
vim.opt.tabstop = 4                 -- 一个 Tab 显示为 4 个空格宽度
vim.opt.softtabstop = 4             -- 编辑时按 Tab 插入 4 个空格
vim.opt.shiftwidth = 4              -- 自动缩进使用 4 个空格
vim.opt.expandtab = true            -- 将 Tab 转换为空格

-- 用户界面配置
vim.opt.number = true               -- 显示绝对行号
vim.opt.relativenumber = true       -- 显示相对行号（便于跳转）
vim.opt.cursorline = true           -- 高亮当前行
vim.opt.splitbelow = true           -- 新垂直分割窗口在下方打开
vim.opt.splitright = true           -- 新水平分割窗口在右侧打开
vim.opt.showmode = false            -- 隐藏模式提示（VSCode 底部状态栏已有显示）

-- 编辑器行为配置
vim.opt.wrap = false                -- 默认不自动换行（Markdown 文件除外）
vim.opt.swapfile = false            -- 不创建交换文件
vim.opt.showmatch = true            -- 高亮匹配的括号
vim.opt.signcolumn = "yes"          -- 始终显示标记列（避免文本抖动）
vim.opt.hidden = true               -- 允许隐藏未保存的缓冲区
vim.opt.shortmess:append("c")       -- 简化补全菜单消息
vim.opt.encoding = "utf-8"          -- 设置编码为 UTF-8
vim.opt.cmdheight = 2               -- 命令区域高度（显示完整消息）

-- 代码折叠配置
vim.opt.foldmethod = "indent"       -- 基于缩进折叠
vim.opt.foldlevel = 99              -- 默认展开所有折叠

-- 设置 Leader 键（用于触发自定义快捷键）
-- 在lazy.lua中有配置
vim.g.mapleader = " "               -- 全局 Leader 键为空格
vim.g.maplocalleader = " "          -- 本地 Leader 键为空格

-- 禁用空格键的默认功能，将其专用于 Leader 键
vim.api.nvim_set_keymap("n", "<Space>", "<Nop>", {
    noremap = true,      -- 非递归映射
    silent = true,       -- 静默执行，不显示命令
})
