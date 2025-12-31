# VSCode Neovim 快捷键配置提示词

## 配置文件结构

```
lua/config/vscode/
├── init.lua          # 主入口文件（自动加载所有模块）
├── modules/          # 功能模块目录
│   ├── code.lua      # 代码相关操作
│   ├── file.lua      # 文件操作
│   ├── text.lua      # 文本编辑操作
│   ├── window.lua    # 窗口管理
│   ├── task.lua      # 任务和测试
│   └── panel.lua     # 面板控制
└── script/           # 辅助脚本目录
```

## 快捷键标准格式

```lua
vim.keymap.set('mode', 'lhs', function()
    vscode.action("vscode.action.name")
end, {
    desc = "$$:分类:子分类:功能描述"
})
```

### 参数说明

| 参数 | 说明 | 常用值 |
|------|------|--------|
| mode | 模式 | `n`(普通), `i`(插入), `v`(可视), `x`(选择), `t`(终端) |
| lhs | 快捷键 | 如 `<leader>wc`, `<C-j>`, `gzf` |
| vscode.action | VSCode动作 | VSCode命令名 |
| desc | 描述 | `$$:分类:子分类:功能描述` 格式 |

## 分类体系

| 分类 | 说明 | 示例 |
|------|------|------|
| 代码 | 代码操作 | 折叠、格式化、重构、导航 |
| 文件 | 文件操作 | 新建、保存、关闭、重命名 |
| 文本 | 文本编辑 | 缩进、移动、删除、替换 |
| 窗口 | 窗口管理 | 分割、布局、标签页、焦点 |
| 任务 | 任务测试 | 运行、调试、测试 |
| 面板 | 面板控制 | 侧边栏、终端、输出面板 |
| 快速 | 快速访问 | 命令面板、符号搜索、文件搜索 |

## 模块函数封装模式

```lua
-- 定义功能模块
local M = {}

M.subcategory = {
    actionName = function()
        vscode.action("vscode.action.name")
    end,
    -- 更多功能...
}

-- 注册快捷键
vim.keymap.set('n', '<leader>key', M.subcategory.actionName, {
    desc = "$$:分类:子分类:功能描述"
})

return M
```

## 添加快捷键流程

1. **确定目标模块**：根据功能选择对应的模块文件
2. **查找VSCode动作**：使用 `Developer: Show Keyboard Shortcuts` 查找
3. **选择快捷键**：确保不与现有快捷键冲突
4. **添加配置**：按标准格式添加到对应模块

## 示例

### 示例1：简单快捷键
```lua
vim.keymap.set('n', '<leader>fs', function()
    vscode.action("workbench.action.files.save")
end, {
    desc = "$$:文件:操作:保存当前文件"
})
```

### 示例2：模块化封装
```lua
-- 在 code.lua 中添加
M.format = {
    formatDocument = function()
        vscode.action("editor.action.formatDocument")
    end,
    formatSelection = function()
        vscode.action("editor.action.formatSelection")
    end,
}

vim.keymap.set('n', '<leader>cf', M.format.formatDocument, {
    desc = "$$:代码:格式化:格式化当前文档"
})
```

### 示例3：多模式快捷键
```lua
vim.keymap.set({'n', 'v'}, '<leader>ca', function()
    vscode.action("editor.action.codeAction")
end, {
    desc = "$$:代码:辅助:代码操作"
})
```

## 常用VSCode动作参考

| 功能 | VSCode Action |
|------|---------------|
| 保存 | `workbench.action.files.save` |
| 关闭 | `workbench.action.closeActiveEditor` |
| 命令面板 | `workbench.action.showCommands` |
| 文件搜索 | `workbench.action.quickOpen` |
| 符号搜索 | `workbench.action.gotoSymbol` |
| 格式化 | `editor.action.formatDocument` |
| 代码操作 | `editor.action.codeAction` |
| 重命名 | `editor.action.rename` |
| 跳转定义 | `editor.action.goToDeclaration` |
| 查找引用 | `editor.action.goToReferences` |
| 折叠所有 | `editor.foldAll` |
| 展开所有 | `editor.unfoldAll` |

---

**使用方式**：将此提示词内容提供给AI，加上你的快捷键需求，AI将自动生成符合规范的配置代码。
