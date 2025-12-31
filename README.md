# VSCode Neovim 配置

一个功能完整的 VSCode Neovim 配置，提供流畅的 Vim 编辑体验，让您在 VSCode 中享受高效的键盘操作。

## ✨ 特性

- 🎯 **模块化配置** - 代码按功能模块组织，易于维护和扩展
- ⌨️ **丰富的快捷键** - 覆盖代码操作、文件管理、窗口控制、任务执行等
- 🚀 **快捷键提示工具** - 内置命令查看和 HTML 速查表生成
- 🔧 **智能工具** - 多光标操作、代码折叠、LSP 辅助
- 📦 **轻量级** - 无需额外插件依赖（除必需的 jump 扩展）

## 💡个人想法

### 使用历程

**Vim → Neovim → VSCode → VSCode Vim → VSCode Neovim**

从纯 Vim/Neovim 到 VSCode，因为 VSCode 在调试、语言服务、扩展生态方面更强大。但在 VSCode 中使用 `vscode-vim` 时遇到了：

- ⚠️ 编辑卡顿
- ⚠️ 快捷键配置分散（在 keybindings.json 中，不便维护）
- ⚠️ 与真实 Vim 习惯差异大

切换到 `vscode-neovim` 后这些问题得到完美解决。

### 设计原则

- **配置集中**：所有配置写在 Lua 中，易于维护
- **轻量级**：不依赖 Neovim 插件，充分利用 VSCode 原生能力
- **实用优先**：只配置真正需要的快捷键，VSCode 原生功能已足够

### 项目目标

在 VSCode 中提供流畅的 Vim 编辑体验，同时保持 VSCode 强大的功能集成。

## 📋 依赖要求

### 必需依赖

- **VSCode Neovim** 插件: >= 1.18.24
  - [插件地址](https://marketplace.visualstudio.com/items?itemName=asvetliakov.vscode-neovim)
- **Neovim**: >= 0.11.5
  - [下载地址](https://neovim.io/)
- **wenfangdu.jump** 插件
  - [插件地址](https://marketplace.visualstudio.com/items?itemName=wenfangdu.jump)

### 可选依赖

- **Markdown 扩展** - 用于 Markdown 智能粘贴功能
- **Cline** / **Claude Code** - 用于 AI 辅助面板快捷键

## 🚀 安装

### 方式一：使用 Git clone（推荐）

```bash
# 1. 备份现有 Neovim 配置
mv ~/.config/nvim ~/.config/nvim.bak

# 2. 克隆配置到 nvim 目录
git clone https://github.com/1225754321/vscode_neovim.git ~/.config/nvim

# 3. 重启 VSCode Neovim
# 使用快捷键 <leader>qr 重启 Neovim
```

### Windows 用户

```powershell
# 1. 备份现有配置
Move-Item $env:LOCALAPPDATA\nvim $env:LOCALAPPDATA\nvim.bak

# 2. 克隆配置
git clone https://github.com/1225754321/vscode_neovim.git $env:LOCALAPPDATA\nvim

# 3. 重启 VSCode Neovim
```

### 方式二：手动复制

1. 下载项目 ZIP 文件
2. 解压后复制 `init.lua` 和 `lua/` 目录到您的 Neovim 配置目录
3. 重启 VSCode Neovim

## ⚙️VSCode配置(推荐)

<details>
<summary>点击展开 VSCode 资源管理器和复合键配置</summary>

### VSCode 资源管理器快捷键（强烈推荐）

在 VSCode 的 `keybindings.json` 中添加以下配置，让资源管理器操作更符合 Vim 习惯：

```json
[
    // 新建文件
    {
        "key": "i",
        "command": "explorer.newFile",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceIsRoot && !explorerResourceReadonly && !inputFocus"
    },
    // 新建目录
    {
        "key": "o",
        "command": "explorer.newFolder",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceIsRoot && !explorerResourceReadonly && !inputFocus"
    },
    // 刷新
    {
        "key": "r",
        "command": "workbench.files.action.refreshFilesExplorer",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceIsRoot && !explorerResourceReadonly && !inputFocus"
    },
    // 重命名
    {
        "key": "a",
        "command": "renameFile",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceIsRoot && !explorerResourceReadonly && !inputFocus"
    },
    // 删除
    {
        "key": "d",
        "command": "deleteFile",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceIsRoot && !explorerResourceReadonly && !inputFocus"
    },
    // 剪切
    {
        "key": "x",
        "command": "filesExplorer.cut",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceIsRoot && !inputFocus"
    },
    // 复制
    {
        "key": "y",
        "command": "filesExplorer.copy",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceIsRoot && !inputFocus"
    },
    // 粘贴
    {
        "key": "p",
        "command": "filesExplorer.paste",
        "when": "explorerViewletVisible && filesExplorerFocus && !explorerResourceReadonly && !inputFocus"
    },
    // 快速返回编辑器（强烈推荐！）
    {
        "key": "ctrl+alt+1",
        "command": "workbench.action.focusFirstEditorGroup"
    }
]
```

**使用方法**：在资源管理器中，使用以下快捷键操作文件/目录：

| 快捷键 | 功能 |
|--------|------|
| `i` | 新建文件 |
| `o` | 新建目录 |
| `r` | 刷新 |
| `a` | 重命名 |
| `d` | 删除 |
| `x` | 剪切 |
| `y` | 复制 |
| `p` | 粘贴 |
| `Ctrl+;` | 触发自定义布局配置 |
| `Ctrl+Alt+;` | **快速返回编辑器**（重要！） |

### VSCode Neovim 复合键配置（推荐）

在 VSCode 的 `settings.json` 中添加 `jk` 复合键，在插入模式下快速退出并自动保存：

```json
{
    "vscode-neovim.compositeKeys": {
        "jk": {
            "command": "vscode-neovim.lua",
            "args": [
                [
                    "local code = require('vscode')",
                    "code.action('vscode-neovim.escape')",
                    "code.action('workbench.action.files.save')"
                ]
            ]
        }
    },
    // 启用vscode的光标平滑移动, 这个会影响性能, 但是如果电脑比较好的话建议是打开的, 效果看起来会好很多.
    "editor.cursorSmoothCaretAnimation": "on",
}
```

**使用方法**：在插入模式下输入 `jk` 即可快速退出到普通模式并自动保存文件。

</details>

## 📖 使用指南

### 快捷键查看

本项目提供了两种方式查看快捷键：

#### 方式一：命令行查看

在 Vscode Neovim 中执行以下命令:

```vim
:KeymapsUser
```

这将在 VSCode 中打开一个临时文件，显示所有用户自定义的快捷键。

#### 方式二：HTML 速查表

修改自定义快捷键配置后,可以使用该命令生成并在浏览器中打开 HTML 格式的快捷键速查表:

```vim
:KeymapCheatsheet        # 使用已存在的速查表
:KeymapCheatsheet R      # 重新生成速查表（不打开）
:KeymapCheatsheet RO     # 重新生成并打开速查表
```

![alt text](docs/KeymapCheatsheet.png)

#### 方式三：快捷键触发

在普通模式下按 `<leader>?` 查看快捷键列表。

这将在 VSCode 中打开一个临时文件，显示所有用户自定义的快捷键。

### 快捷键冲突检测

检查快捷键冲突:

```vim
:KeymapScan
```

## ⌨️ 快捷键概览

### 代码操作

| 快捷键 | 功能描述 |
|--------|----------|
| `zR` | 展开所有折叠 |
| `zM` | 折叠所有代码 |
| `zo` | 展开当前折叠 |
| `zc` | 折叠当前代码块 |
| `K` | 显示悬停信息 |
| `<leader>cf` | 格式化文档 |
| `<leader>cn` | 重命名符号 |
| `<leader>cr` | 重构（v 模式） |
| `<leader>cl` | 快速修复 |
| `g[` | 跳转到上一个问题 |
| `g]` | 跳转到下一个问题 |
| `<C-j>` | 选择下一个建议 |
| `<C-k>` | 选择上一个建议 |

### 文件操作

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>fo` | 快速打开文件 |
| `<leader>fs` | 保存当前文件 |
| `<leader>fr` | 打开最近文件 |

### 文本编辑

| 快捷键 | 功能描述 |
|--------|----------|
| `>` | 增加选中行缩进（v 模式） |
| `<` | 减少选中行缩进（v 模式） |
| `p` | 粘贴后保存 |
| `<leader>mp` | Markdown 智能粘贴 |
| `<C-d>` | 向下添加光标选择 |
| `<C-u>` | 向上添加光标选择 |

### 窗口管理

#### 编辑器布局

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>\|` | 垂直分割 |
| `<leader>-` | 水平分割 |
| `<leader>wg` | 关闭编辑器组 |
| `<leader>w]` | 下一个编辑器组 |
| `<leader>w[` | 上一个编辑器组 |
| `<leader>wL` | 切换编辑器布局 |

#### 标签页

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>wc` | 关闭当前标签页 |
| `<leader>wa` | 关闭所有标签页 |
| `<leader>wo` | 关闭其他标签页 |
| `<leader>wl` | 关闭左侧标签页 |
| `<leader>wr` | 关闭右侧标签页 |
| `<leader>wn` | 新建标签页 |
| `<C-l>` | 下一个标签页 |
| `<C-h>` | 上一个标签页 |

#### 窗口

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>wN` | 新建窗口 |
| `<leader>wC` | 关闭窗口 |
| `<leader>ww` | 下一个窗口 |
| `<leader>wW` | 上一个窗口 |

#### 导航

| 快捷键 | 功能描述 |
|--------|----------|
| `gf` | 向前导航 |
| `gb` | 向后导航 |

### 任务和测试

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>tl` | 显示任务列表 |
| `<leader>tk` | 终止当前任务 |
| `<leader>td` | 配置默认测试任务 |
| `<leader>tr` | 运行任务 |
| `<leader>tt` | 运行测试 |
| `<leader>tc` | 配置任务运行器 |

### 面板控制

#### 侧边栏

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>bb` | 切换侧边栏 |
| `<leader>bf` | 聚焦侧边栏 |
| `<leader>be` | 打开资源管理器 |
| `<leader>bs` | 打开搜索 |
| `<leader>bg` | 打开源代码管理 |
| `<leader>bx` | 打开扩展 |
| `<leader>bc` | 打开 Cline 面板 |
| `<leader>bC` | 打开 Claude Code 面板 |
| `<leader>bB` | 切换辅助侧边栏 |

#### 底部面板

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>pp` | 切换面板 |
| `<leader>pt` | 聚焦终端 |
| `<leader>pT` | 新建终端 |
| `<leader>p\` | 切换终端 |
| `<leader>po` | 打开输出面板 |
| `<leader>pm` | 打开问题面板 |
| `<leader>pd` | 打开调试控制台 |

#### 视图模式

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>vf` | 切换全屏 |
| `<leader>vz` | 切换禅模式 |
| `<leader>vc` | 切换居中布局 |
| `<leader>vb` | 切换面包屑 |
| `<leader>vm` | 切换缩略图 |

#### 快速访问

| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>qc` | 命令面板 |
| `<leader>qf` | 快速打开 |
| `<leader>qs` | 打开设置 |
| `<leader>qk` | 键盘快捷键 |
| `<leader>qp` | Markdown 预览 |
| `<leader>qP` | Markdown 预览（侧边） |
| `<leader>qr` | 重启 Neovim |

## 📁 项目结构

```
nvim/
├── init.lua                           # 主入口文件
├── lua/
│   └── config/
│       ├── basic.lua                   # 基础配置
│       ├── keymaps.lua                 # 通用键盘映射
│       └── vscode/                     # VSCode 专用配置
│           ├── init.lua                # VSCode 配置入口
│           ├── pre.lua                 # 前置设置
│           ├── utils.lua               # 工具函数
│           ├── KEYMAP_PROMPT.md        # 快捷键配置提示文档
│           ├── modules/                # 功能模块
│           │   ├── code.lua           # 代码操作
│           │   ├── file.lua           # 文件操作
│           │   ├── text.lua           # 文本编辑
│           │   ├── window.lua         # 窗口管理
│           │   ├── task.lua           # 任务和测试
│           │   └── panel.lua          # 面板控制
│           └── script/                # 辅助脚本
│               ├── vscode_whichkey.lua       # 快捷键提示工具
│               ├── nvim_keymap_cheatsheet.html # HTML 速查表模板
│               └── check_keymap_duplicates.lua # 快捷键冲突检测
```

## 🔧 自定义配置

### 添加新的快捷键

快捷键遵循统一的描述格式：`$$:分类:子分类:功能描述`

```lua
-- 在对应的模块文件中添加
vim.keymap.set('n', '<leader>你的快捷键', function()
    vscode.action("vscode.action.name")
end, {
    desc = "$$:分类:子分类:功能描述"
})
```

### 添加新模块

1. 在 `lua/config/vscode/modules/` 目录下创建新的模块文件
2. 定义模块函数和快捷键映射
3. 在 `lua/config/vscode/init.lua` 中添加 `require('config.vscode.modules.你的模块')`

示例：

```lua
-- lua/config/vscode/modules/mymodule.lua
local utils = require('config.vscode.utils')
local M = {}

M.my_function = function()
    utils.safe_action("vscode.action.name")
end

vim.keymap.set('n', '<leader>mx', M.my_function, {
    desc = "$$:我的分类:我的子分类:我的功能"
})

return M
```

### 使用 AI 快速生成快捷键

`lua/config/vscode/KEYMAP_PROMPT.md` 文件提供了标准的配置格式和示例。将此提示词提供给 AI，可以快速生成符合项目规范的快捷键代码。

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 🔗 相关链接

- [VSCode Neovim 插件](https://marketplace.visualstudio.com/items?itemName=asvetliakov.vscode-neovim)
- [Neovim 官方文档](https://neovim.io/doc/)
- [wenfangdu.jump 插件](https://marketplace.visualstudio.com/items?itemName=wenfangdu.jump)

## 📝 更新日志

查看 [CHANGELOG.md](CHANGELOG.md) 了解版本更新历史。

## ⭐ Star History

如果这个项目对您有帮助，请给一个 Star ⭐
