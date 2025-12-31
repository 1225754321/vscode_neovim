--[[
  VSCode Neovim: 快捷键提示和速查表工具

  功能描述：显示用户自定义快捷键，生成 HTML 格式的速查表

  命令：
  | 命令              | 功能描述                          |
  |-------------------|----------------------------------|
  | :UserKeymaps      | 显示所有用户自定义快捷键          |
  | :KeymapCheatsheet | 生成并打开 HTML 格式的速查表      |
  | <leader>?         | 触发快捷键显示                    |

  描述格式支持：
  - 使用 $$:分类:子分类:描述 格式组织快捷键
  - 自动识别默认映射和用户自定义映射
  - 支持中英文分类名

  速查表功能：
  | 参数 | 功能描述                  |
  |------|--------------------------|
  | R    | 重新生成速查表（不打开）  |
  | RO   | 重新生成并打开速查表      |
]]
-- lua/config/vscode/script/vscode_whichkey.lua
local M = {}

-- =====================================================
-- 模块常量定义
-- =====================================================

-- 保留的关键词列表（不进行按键拆分）
local PRESERVE_WORDS = {
    ['leader'] = true, ['Leader'] = true, ['LEADER'] = true,
    ['ctrl'] = true, ['Ctrl'] = true, ['CTRL'] = true,
    ['alt'] = true, ['Alt'] = true, ['ALT'] = true,
    ['cmd'] = true, ['Cmd'] = true, ['CMD'] = true,
    ['enter'] = true, ['Enter'] = true, ['ENTER'] = true,
    ['space'] = true, ['Space'] = true, ['SPACE'] = true,
    ['tab'] = true, ['Tab'] = true, ['TAB'] = true,
    ['esc'] = true, ['Esc'] = true, ['ESC'] = true,
    ['backspace'] = true, ['Backspace'] = true,
    ['delete'] = true, ['Delete'] = true
}

-- 默认按键模式（用于识别默认映射）
local DEFAULT_KEY_PATTERNS = {
    "^<Up>$", "^<Down>$", "^<Left>$", "^<Right>$",
    "^<CR>$", "^<Space>$", "^<Tab>$", "^<BS>$",
    "^<Del>$", "^<Esc>$", "^<F%d+>$"
}

-- 内置命令模式（用于识别默认映射）
local BUILTIN_COMMAND_PATTERNS = { "^:", "^<C%-", "^<Plug>" }

-- 显示配置常量
local MAX_LINE_LENGTH = 80
local ITEMS_PER_LINE = 2
local MAX_KEY_WIDTH = 15
local MAX_DESC_WIDTH = 30

-- 存储加载时已存在的映射，用于区分默认映射和用户自定义映射
local DEFAULT_KEYMAPS = {}

-- =====================================================
-- 性能优化：全局缓存机制
-- =====================================================
--
-- 缓存策略：
-- 1. CACHED_KEYMAPS: 缓存所有模式的 keymap 数据，避免重复调用昂贵的 vim.api.nvim_get_keymap
-- 2. LEADER_CONVERT_CACHE: 缓存 leader 键转换结果
-- 3. NORMALIZE_KEY_CACHE: 缓存按键字符串标准化结果
-- 4. SPLIT_SEGMENTS_CACHE: 缓存按键段拆分结果
--
-- 注意：如果动态添加/修改 keymap 后，需要调用 M._clear_caches() 清除缓存
-- 示例：vim.keymap.set('n', '<leader>x', 'echo "test"'); require('config.vscode.script.vscode_whichkey')._clear_caches()
--
-- =====================================================

-- Keymap 缓存（避免重复调用 vim.api.nvim_get_keymap）
local CACHED_KEYMAPS = nil

-- Leader 转换缓存（避免重复计算）
local LEADER_CONVERT_CACHE = {}

-- 标准化按键字符串缓存
local NORMALIZE_KEY_CACHE = {}

-- 按键段拆分缓存
local SPLIT_SEGMENTS_CACHE = {}

-- 清除缓存
-- 在动态添加/修改 keymap 后调用此函数，确保下次使用时获取最新数据
-- 示例：
--   vim.keymap.set('n', '<leader>x', 'echo "test"')
--   require('config.vscode.script.vscode_whichkey')._clear_caches()
function M._clear_caches()
    CACHED_KEYMAPS = nil
    LEADER_CONVERT_CACHE = {}
    NORMALIZE_KEY_CACHE = {}
    SPLIT_SEGMENTS_CACHE = {}
end

-- 获取缓存的 keymap 数据（避免重复调用 vim.api.nvim_get_keymap）
local function get_cached_keymaps()
    if not CACHED_KEYMAPS then
        CACHED_KEYMAPS = {}
        local modes = { 'n', 'v', 'i', 'x', 's', 't', 'c', 'o' }
        for _, mode in ipairs(modes) do
            CACHED_KEYMAPS[mode] = vim.api.nvim_get_keymap(mode)
        end
    end
    return CACHED_KEYMAPS
end

-- 初始化：在启动时记录默认映射
function M._init_default_keymaps()
    if vim.g.vscode_whichkey_initialized then
        return
    end

    local modes = { 'n', 'v', 'i', 'x', 's', 't', 'c', 'o' }
    for _, mode in ipairs(modes) do
        DEFAULT_KEYMAPS[mode] = {}
        local maps = vim.api.nvim_get_keymap(mode)
        for _, km in ipairs(maps) do
            DEFAULT_KEYMAPS[mode][km.lhs] = true
        end
    end

    vim.g.vscode_whichkey_initialized = true
    -- 初始化后清除缓存，确保首次使用时获取最新数据
    CACHED_KEYMAPS = nil
end

-- 辅助函数：将实际的leader键转换为<leader>字符串（带缓存）
local function convert_leader_in_lhs(lhs)
    -- 检查缓存
    if LEADER_CONVERT_CACHE[lhs] then
        return LEADER_CONVERT_CACHE[lhs]
    end

    local leader = vim.g.mapleader or '\\'
    local result

    if leader == ' ' then
        if lhs:sub(1, 2) == '  ' then
            result = '<leader><leader>' .. lhs:sub(3)
        elseif lhs:sub(1, 1) == ' ' then
            result = '<leader>' .. lhs:sub(2)
        else
            result = lhs
        end
    elseif leader and leader ~= '' then
        if lhs:sub(1, #leader) == leader then
            result = '<leader>' .. lhs:sub(#leader + 1)
        else
            result = lhs
        end
    else
        result = lhs
    end

    -- 缓存结果
    LEADER_CONVERT_CACHE[lhs] = result
    return result
end

-- 辅助函数：获取映射的显示内容
local function get_rhs_display(km)
    if km.callback then
        return "<Lua函数>"
    elseif km.rhs == nil then
        return "<空>"
    else
        local rhs = tostring(km.rhs)
        if #rhs > 40 then
            rhs = rhs:sub(1, 37) .. "..."
        end
        rhs = rhs:gsub("\n", " ")
        rhs = rhs:gsub("\r", " ")
        return rhs
    end
end

-- =====================================================
-- 公共按键处理辅助函数
-- =====================================================

-- 将按键字符串转换为规范化格式（使用 + 作为分隔符）
-- @param lhs 原始按键字符串（如 "<leader>ww" 或 "<C-w>"）
-- @param leader_case leader 的大小写形式（'leader', 'LEADER' 等）
-- @return 规范化后的按键字符串（如 "leader + w + w" 或 "Ctrl + w"）
local function normalize_key_string(lhs, leader_case)
    leader_case = leader_case or 'leader'

    -- 检查缓存
    local cache_key = lhs .. '|' .. leader_case
    if NORMALIZE_KEY_CACHE[cache_key] then
        return NORMALIZE_KEY_CACHE[cache_key]
    end

    -- 转换特殊按键格式（优化：合并部分 gsub 调用）
    local result = lhs
        -- 修饰键组合
        :gsub('<C%-(.-)>', function(key) return 'Ctrl + ' .. key:upper() end)
        :gsub('<M%-(.-)>', function(key) return 'Alt + ' .. key:upper() end)
        :gsub('<D%-(.-)>', function(key) return 'Cmd + ' .. key:upper() end)
        -- 特殊单键
        :gsub('<CR>', 'Enter')
        :gsub('<Space>', 'Space')
        :gsub('<Tab>', 'Tab')
        :gsub('<Esc>', 'Esc')
        :gsub('<BS>', 'Backspace')
        :gsub('<Del>', 'Delete')
        :gsub('<lt>', '<')
        :gsub('<Bar>', '|')
        -- Leader 替换（放在最后以避免多次替换）
        :gsub('<leader>', leader_case .. ' + ')
        -- 移除其他特殊键
        :gsub('<.->', '')

    -- 移除多余的空格并规范大小写
    result = result:gsub('%s+', ' '):gsub('^%s+', ''):gsub('%s+$', '')

    -- 缓存结果
    NORMALIZE_KEY_CACHE[cache_key] = result
    return result
end

-- 将按键字符串拆分为按 + 分隔的段，并将连续字母拆分为单个字符（带缓存）
-- @param key_string 规范化后的按键字符串（如 "leader + ww"）
-- @return 按 + 分隔的按键段数组（如 {"leader", "w", "w"}）
local function split_key_segments(key_string)
    -- 检查缓存
    if SPLIT_SEGMENTS_CACHE[key_string] then
        return SPLIT_SEGMENTS_CACHE[key_string]
    end

    local segments = {}

    for segment in key_string:gmatch('[^%+]+') do
        segment = segment:gsub('^%s+', ''):gsub('%s+$', '') -- 去除首尾空格

        -- 如果这个段落是需要保留的关键词，直接添加
        if PRESERVE_WORDS[segment] then
            table.insert(segments, segment)
        else
            -- 按字符遍历，连续字母拆分，非字母单独成段
            local i = 1
            while i <= #segment do
                local char = segment:sub(i, i)

                -- 如果是字母，收集连续字母并拆分
                if char:match('[a-zA-Z]') then
                    local letters = char
                    i = i + 1
                    while i <= #segment and segment:sub(i, i):match('[a-zA-Z]') do
                        letters = letters .. segment:sub(i, i)
                        i = i + 1
                    end
                    -- 多个连续字母拆分成单个字符
                    for c in letters:gmatch('.') do
                        table.insert(segments, c)
                    end
                else
                    -- 非字母字符单独添加
                    table.insert(segments, char)
                    i = i + 1
                end
            end
        end
    end

    -- 缓存结果
    SPLIT_SEGMENTS_CACHE[key_string] = segments
    return segments
end

-- =====================================================
-- 判断是否为用户自定义映射
local function is_user_keymap(km, mode)
    -- 有描述的视为用户自定义
    if km.desc and km.desc ~= "" then
        return true
    end

    -- 在默认映射中的返回 false
    if DEFAULT_KEYMAPS[mode] and DEFAULT_KEYMAPS[mode][km.lhs] then
        return false
    end

    local lhs = km.lhs

    -- 单个字母或数字键不是用户自定义
    if #lhs == 1 and lhs:match("^[a-zA-Z0-9]$") then
        return false
    end

    -- 检查是否为默认按键
    for _, pattern in ipairs(DEFAULT_KEY_PATTERNS) do
        if lhs:match(pattern) then
            return false
        end
    end

    -- leader 开头的视为用户自定义
    local converted_lhs = convert_leader_in_lhs(lhs)
    if converted_lhs:match("^<leader>") then
        return true
    end

    -- 检查是否为内置命令
    local rhs = tostring(km.rhs or "")
    for _, pattern in ipairs(BUILTIN_COMMAND_PATTERNS) do
        if rhs:match(pattern) then
            return false
        end
    end

    return true
end

-- 解析描述格式: $$:大类:小类:功能描述
local function parse_custom_desc(desc)
    if not desc or desc == "" then
        return nil
    end

    -- 检查是否以 $$ 开头
    if not desc:match("^%$%$") then
        return nil
    end

    -- 移除 $$ 前缀并分割
    local content = desc:sub(3)
    local parts = {}

    for part in content:gmatch("([^:]+)") do
        table.insert(parts, part)
    end

    -- 至少需要大类和小类
    if #parts < 2 then
        return nil
    end

    return {
        category = parts[1] or "",
        subcategory = parts[2] or "",
        description = parts[3] or parts[2] or ""
    }
end

-- 新的紧凑显示函数
function M.get_formatted_keymaps_compact()
    M._init_default_keymaps()

    -- 使用缓存的 keymap 数据
    local keymaps_cache = get_cached_keymaps()
    local modes = { 'n', 'v', 'i' }
    local result_lines = {}
    local total_mappings = 0

    -- 简单标题
    table.insert(result_lines, "====================================================")
    table.insert(result_lines, "             用户自定义快捷键映射")
    table.insert(result_lines, "====================================================")
    table.insert(result_lines, "")

    for _, mode in ipairs(modes) do
        local keymaps = keymaps_cache[mode]
        local user_keymaps = {}

        for _, km in ipairs(keymaps) do
            if is_user_keymap(km, mode) then
                table.insert(user_keymaps, {
                    lhs = convert_leader_in_lhs(km.lhs),
                    desc = km.desc or get_rhs_display(km),
                    km = km
                })
            end
        end

        if #user_keymaps > 0 then
            local mode_name = ({
                n = "NORMAL模式",
                v = "VISUAL模式",
                i = "INSERT模式"
            })[mode] or string.upper(mode) .. "模式"

            table.insert(result_lines, "【" .. mode_name .. "】")
            table.insert(result_lines, string.rep("─", 50))

            -- 排序：<leader>映射排前面
            table.sort(user_keymaps, function(a, b)
                local a_has_leader = a.lhs:match("^<leader>")
                local b_has_leader = b.lhs:match("^<leader>")

                if a_has_leader and not b_has_leader then
                    return true
                elseif not a_has_leader and b_has_leader then
                    return false
                else
                    return a.lhs < b.lhs
                end
            end)

            -- 计算列宽
            local max_key_width = 0
            local max_desc_width = 0
            for _, item in ipairs(user_keymaps) do
                max_key_width = math.max(max_key_width, #item.lhs)
                max_desc_width = math.max(max_desc_width, #item.desc)
            end

            -- 限制最大宽度
            max_key_width = math.min(max_key_width, MAX_KEY_WIDTH)
            max_desc_width = math.min(max_desc_width, MAX_DESC_WIDTH)

            -- 每行显示2个映射
            local items_per_line = ITEMS_PER_LINE
            for i = 1, #user_keymaps, items_per_line do
                local line = "  "

                for j = 0, items_per_line - 1 do
                    if i + j <= #user_keymaps then
                        local item = user_keymaps[i + j]
                        local key = string.format("%-" .. max_key_width .. "s", item.lhs)
                        local desc = item.desc

                        -- 截断过长的描述
                        if #desc > max_desc_width then
                            desc = desc:sub(1, max_desc_width - 3) .. "..."
                        end

                        line = line .. string.format("%s : %-" .. max_desc_width .. "s", key, desc)
                        total_mappings = total_mappings + 1

                        -- 如果不是行末，添加分隔符
                        if j < items_per_line - 1 and i + j < #user_keymaps then
                            line = line .. "    "
                        end
                    end
                end

                table.insert(result_lines, line)
            end

            table.insert(result_lines, "")
        end
    end

    if total_mappings == 0 then
        table.insert(result_lines, "未找到用户自定义的按键映射。")
        table.insert(result_lines, "")
    else
        table.insert(result_lines, string.rep("=", 50))
        table.insert(result_lines, string.format("总计: %d 个映射 (每行显示2个)", total_mappings))
        table.insert(result_lines, string.rep("=", 50))
    end

    -- 添加说明
    table.insert(result_lines, "")
    table.insert(result_lines, "提示: 按 'q' 或 'ESC' 关闭窗口")
    table.insert(result_lines, "      <leader>按键已统一显示为<leader>")

    return table.concat(result_lines, '\n')
end

-- 更紧凑的版本：按分类显示 $$ 前缀的映射
function M.get_formatted_keymaps_super_compact()
    M._init_default_keymaps()

    -- 使用缓存的 keymap 数据
    local keymaps_cache = get_cached_keymaps()
    local modes = { 'n', 'v', 'i' }
    local result_lines = {}
    local total_mappings = 0

    -- 收集并分类所有映射
    local categorized_mappings = {}

    for _, mode in ipairs(modes) do
        local keymaps = keymaps_cache[mode]

        for _, km in ipairs(keymaps) do
            -- 只处理用户自定义的且有 desc 的映射
            if is_user_keymap(km, mode) and km.desc then
                -- 解析自定义描述
                local parsed = parse_custom_desc(km.desc)

                if parsed then
                    -- 按大类和小类分组，忽略模式
                    local category_key = parsed.category .. "|" .. parsed.subcategory

                    if not categorized_mappings[category_key] then
                        categorized_mappings[category_key] = {
                            category = parsed.category,
                            subcategory = parsed.subcategory,
                            mappings = {}
                        }
                    end

                    table.insert(categorized_mappings[category_key].mappings, {
                        mode = mode,
                        lhs = convert_leader_in_lhs(km.lhs),
                        desc = parsed.description
                    })

                    total_mappings = total_mappings + 1
                end
            end
        end
    end

    -- 标题（紧凑）
    table.insert(result_lines,
        "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    table.insert(result_lines, "  用户自定义快捷键")
    table.insert(result_lines,
        "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

    if total_mappings == 0 then
        table.insert(result_lines, "未找到带有 $$ 前缀的自定义映射")
        table.insert(result_lines, "")
        table.insert(result_lines, "示例配置:")
        table.insert(result_lines, '  vim.keymap.set("n", "<leader>w", ":w<CR>",')
        table.insert(result_lines, '    { desc = "$$:文件:编辑:保存文件" })')
        table.insert(result_lines, '  vim.keymap.set("n", "<leader>q", ":q<CR>",')
        table.insert(result_lines, '    { desc = "$$:文件:操作:退出" })')
    else
        -- 获取排序后的分类键
        local sorted_keys = {}
        for key, _ in pairs(categorized_mappings) do
            table.insert(sorted_keys, key)
        end

        -- 排序: 大类 → 小类 → 模式 → 按键
        table.sort(sorted_keys, function(a, b)
            local parts_a = vim.split(a, "|", {
                plain = true
            })
            local parts_b = vim.split(b, "|", {
                plain = true
            })

            if parts_a[1] ~= parts_b[1] then
                return parts_a[1] < parts_b[1]
            else
                return parts_a[2] < parts_b[2]
            end
        end)

        -- 按分类显示
        for _, key in ipairs(sorted_keys) do
            local data = categorized_mappings[key]

            -- 排序同一分类下的映射（按模式 → 按键）
            table.sort(data.mappings, function(a, b)
                if a.mode ~= b.mode then
                    return a.mode < b.mode
                else
                    return a.lhs < b.lhs
                end
            end)

            -- 分类头和所有映射在同一行，超长则换行
            local category_head = data.category .. ":" .. data.subcategory .. "  "
            local mapping_parts = {}

            for _, mapping in ipairs(data.mappings) do
                local mode_mark = (({
                    n = "N:",
                    v = "V:",
                    i = "I:"
                })[mapping.mode] or string.upper(mapping.mode) .. ":")
                table.insert(mapping_parts, mode_mark .. mapping.lhs .. ":" .. mapping.desc)
            end

            -- 检查是否需要换行（超过MAX_LINE_LENGTH字符）
            local all_content = category_head .. table.concat(mapping_parts, "  ")
            local max_line_length = MAX_LINE_LENGTH

            if #all_content <= max_line_length then
                -- 不需要换行
                table.insert(result_lines, all_content)
            else
                -- 需要换行，分类头单独一行
                table.insert(result_lines, category_head)

                -- 映射部分换行显示
                local current_line = ""
                for _, part in ipairs(mapping_parts) do
                    local test_line = current_line == "" and part or current_line .. "  " .. part

                    if #test_line <= max_line_length then
                        current_line = test_line
                    else
                        if current_line ~= "" then
                            table.insert(result_lines, current_line)
                        end
                        current_line = "  " .. part
                    end
                end

                if current_line ~= "" then
                    table.insert(result_lines, current_line)
                end
            end
        end

        table.insert(result_lines,
            "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        table.insert(result_lines, string.format("  总计 %d 个映射 | 按 q/ESC 关闭", total_mappings))
        table.insert(result_lines,
            "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    end

    return table.concat(result_lines, '\n')
end

-- 跨平台临时文件路径处理
local function get_temp_file_path()
    -- 优先使用 Neovim 内置的 tempname()，自动处理跨平台路径
    local temp_name = vim.fn.tempname()

    -- tempname() 返回的路径可能没有扩展名，需要替换为 .txt
    -- 使用路径分隔符兼容方式
    local path_sep = package.config:sub(1, 1) -- 获取系统路径分隔符
    local temp_dir = vim.fn.fnamemodify(temp_name, ':h')
    local temp_file = temp_dir .. path_sep .. 'nvim_keymaps_' .. os.time() .. '.txt'

    return temp_file
end

-- 改进的临时文件处理
function M.show_in_vscode()
    if not vim.g.vscode then
        vim.notify("此功能仅在 vscode-neovim 中可用", vim.log.levels.WARN)
        return
    end

    -- 使用超级紧凑版（每行3个）
    local message = M.get_formatted_keymaps_super_compact()

    -- 获取跨平台临时文件路径
    local temp_file = get_temp_file_path()

    -- 将消息写入临时文件
    local file, err = io.open(temp_file, 'w')
    if not file then
        vim.notify('创建临时文件失败: ' .. err .. ', 路径: ' .. temp_file, vim.log.levels.ERROR)
        return
    end
    file:write(message)
    file:close()

    -- 打开临时文件（使用 fnameescape 处理特殊字符）
    vim.cmd('edit ' .. vim.fn.fnameescape(temp_file))

    -- 设置文件类型和属性
    vim.cmd('set filetype=text')
    vim.cmd('setlocal buftype=nofile')
    vim.cmd('setlocal bufhidden=hide')
    vim.cmd('setlocal noswapfile')
    vim.cmd('setlocal readonly')
    vim.cmd('setlocal nomodifiable')
end

-- =====================================================
-- HTML 速查表生成功能
-- =====================================================

-- 分类映射表：支持中英文分类名
local CATEGORY_MAP = {
    -- 中文分类
    ['代码'] = 'code',
    ['任务'] = 'task',
    ['快速'] = 'quick',
    ['文件'] = 'file',
    ['文本'] = 'text',
    ['窗口'] = 'window',
    ['视图'] = 'view',
    ['面板'] = 'panel',
    -- 英文分类（直接映射）
    ['code'] = 'code',
    ['task'] = 'task',
    ['quick'] = 'quick',
    ['file'] = 'file',
    ['text'] = 'text',
    ['window'] = 'window',
    ['view'] = 'view',
    ['panel'] = 'panel'
}

-- 获取模板文件路径（基于脚本目录的相对路径）
local function get_template_path()
    -- 获取当前脚本的目录
    local source = debug.getinfo(1, 'S').source
    local script_dir
    if source:sub(1, 1) == '@' then
        script_dir = vim.fn.fnamemodify(source:sub(2), ':h')
    else
        -- 降级方案：使用当前文件目录
        script_dir = vim.fn.expand('%:p:h')
    end
    return script_dir .. '/nvim_keymap_cheatsheet.html'
end

-- 将分类名称规范化为预定义的分类键
local function normalize_category(category)
    if not category then
        return 'quick'
    end
    local lower_key = category:lower()
    -- 先尝试直接匹配（支持英文）
    if CATEGORY_MAP[lower_key] then
        return CATEGORY_MAP[lower_key]
    end
    -- 尝试匹配原始分类名（支持中文）
    if CATEGORY_MAP[category] then
        return CATEGORY_MAP[category]
    end
    -- 未找到匹配，默认为 quick
    return 'quick'
end

-- 将 LHS 按键字符串转换为 JavaScript 友好的格式
-- 使用公共函数 normalize_key_string 和 split_key_segments
local function lhs_to_js_string(lhs)
    -- 规范化按键字符串
    local normalized = normalize_key_string(lhs, 'leader')
    -- 拆分按键段
    local segments = split_key_segments(normalized)
    -- 重新组合
    return table.concat(segments, ' + ')
end

-- 从按键字符串中提取主键用于高亮显示
-- 规则：
--   leader + b1 + b2 → b1 (第二个键，需小写匹配键盘)
--   leader + b1     → Space (leader 键)
--   Ctrl/Alt/Cmd + x → Ctrl/Alt/Cmd (修饰键)
--   其他           → 第一个键（需小写匹配键盘）
-- 使用公共函数 normalize_key_string 和 split_key_segments
local function extract_highlight_key(lhs)
    -- 规范化按键字符串（使用大写 LEADER 以便区分）
    local normalized = normalize_key_string(lhs, 'LEADER')
    -- 拆分按键段
    local segments = split_key_segments(normalized)

    -- 规则1: leader 开头的组合
    if #segments >= 1 and segments[1] == 'LEADER' then
        if #segments >= 3 then
            -- leader + b1 + b2 → 返回 b1 (小写)
            local key = segments[2]:lower()
            if key == "leader" then
                return 'Space'
            end
            return key
        else
            -- leader + b1 → 返回 Space (leader 键)
            return 'Space'
        end
    end

    -- 规则2: 修饰键组合 (Ctrl/Alt/Cmd 开头)
    if #segments >= 1 and (segments[1] == 'Ctrl' or segments[1] == 'Alt' or segments[1] == 'Cmd') then
        return segments[1]
    end

    -- 规则3: 其他情况，返回第一个键（小写）
    if #segments >= 1 then
        local key = segments[1]:lower()
        -- 特殊键直接返回
        if key == 'enter' then return 'Enter' end
        if key == 'tab' then return 'Tab' end
        if key == 'esc' then return 'Esc' end
        if key == 'space' then return 'Space' end
        if key == 'backspace' then return 'Backspace' end
        if key == 'delete' or key == 'del' then return 'Delete' end
        if key == '<' then return ',' end
        if key == '>' then return '.' end
        return key
    end

    -- 降级：返回原始 lhs 的第一个字符（小写）
    return lhs:sub(1, 1):lower()
end

-- 跨平台打开文件
local function open_file_cross_platform(file_path)
    local platform = vim.loop.os_uname().sysname
    local open_cmd

    if platform == 'Darwin' then
        -- macOS
        open_cmd = { 'open', file_path }
    elseif platform == 'Windows_NT' or platform == 'Windows' then
        -- Windows
        open_cmd = { 'cmd', '/c', 'start', '', '""', file_path }
    elseif platform == 'Linux' then
        -- Linux
        open_cmd = { 'xdg-open', file_path }
    else
        vim.notify('不支持的操作系统: ' .. platform, vim.log.levels.ERROR)
        return false
    end

    local result = vim.fn.system(open_cmd)
    if vim.v.shell_error ~= 0 then
        vim.notify('打开文件失败: ' .. tostring(result), vim.log.levels.ERROR)
        return false
    end

    return true
end

-- 收集按键映射并转换为 JavaScript 格式（优化：缓存计算结果）
local function collect_keymaps_as_js()
    M._init_default_keymaps()

    -- 使用缓存的 keymap 数据
    local keymaps_cache = get_cached_keymaps()
    local modes = { 'n', 'v', 'i', 'x', 's', 't', 'c', 'o' }
    local shortcuts = {}

    for _, mode in ipairs(modes) do
        local keymaps = keymaps_cache[mode]

        for _, km in ipairs(keymaps) do
            -- 只处理用户自定义的且有 desc 的映射
            if is_user_keymap(km, mode) and km.desc then
                local parsed = parse_custom_desc(km.desc)

                if parsed then
                    -- 优化：只调用一次 convert_leader_in_lhs，复用结果
                    local converted_lhs = convert_leader_in_lhs(km.lhs)

                    table.insert(shortcuts, {
                        category = normalize_category(parsed.category),
                        key = lhs_to_js_string(converted_lhs),
                        desc = parsed.description,
                        highlightKey = extract_highlight_key(converted_lhs)
                    })
                end
            end
        end
    end

    -- 去重：使用 key + desc 作为唯一标识
    local seen = {}
    local unique_shortcuts = {}
    for _, s in ipairs(shortcuts) do
        local unique_key = s.key .. '|' .. s.desc
        if not seen[unique_key] then
            seen[unique_key] = true
            table.insert(unique_shortcuts, s)
        end
    end

    return unique_shortcuts
end

-- 将 Lua table 转换为 JavaScript 数组字符串
local function shortcuts_to_js_array(shortcuts)
    local lines = { "const shortcuts = [" }

    for _, s in ipairs(shortcuts) do
        -- 转义单引号和反斜杠
        local key_escaped = s.key:gsub("\\", "\\\\"):gsub("'", "\\'")
        local desc_escaped = s.desc:gsub("\\", "\\\\"):gsub("'", "\\'")
        local highlight_escaped = s.highlightKey:gsub("\\", "\\\\"):gsub("'", "\\'")

        local line = string.format(
            "            { category: '%s', key: '%s', desc: '%s', highlightKey: '%s' },",
            s.category,
            key_escaped,
            desc_escaped,
            highlight_escaped
        )
        table.insert(lines, line)
    end

    table.insert(lines, "        ];")
    return table.concat(lines, '\n')
end

-- 读取模板并替换 shortcuts 数组生成 HTML
local function generate_html_from_template(js_array, output_path)
    local template_path = get_template_path()

    -- 读取模板文件
    local template_file = io.open(template_path, 'r')
    if not template_file then
        error('无法读取模板文件: ' .. template_path)
    end

    local template_content = template_file:read('*a')
    template_file:close()

    -- 替换 shortcuts 数组
    local before, after = template_content:match('^(.-)const shortcuts = %['), template_content:match('%];(.*)$')

    if not before or not after then
        error('模板格式错误，无法找到 shortcuts 数组')
    end

    -- 组合新的 HTML 内容
    local new_content = before .. js_array .. after

    -- 写入输出文件
    local output_file = io.open(output_path, 'w')
    if not output_file then
        error('无法创建输出文件: ' .. output_path)
    end

    output_file:write(new_content)
    output_file:close()

    return true
end

-- 主控函数：生成快捷键 HTML 速查表
function M.generate_html_cheatsheet(opts)
    opts = opts or {}
    local force = opts.force or false
    local should_open = opts.open ~= false -- 默认打开

    -- 确定输出路径（nvim 配置目录下的 lua/config/vscode/script/）
    local config_dir = vim.fn.stdpath('config') -- 获取 nvim 配置目录（跨平台）
    -- 跨平台路径拼接（兼容 Windows/macOS/Linux）
    local output_path = table.concat({
        config_dir,
        'lua',
        'config',
        'vscode',
        'script',
        'nvim_keymap_cheatsheet.html'
    }, package.config:sub(1, 1)) -- 使用系统路径分隔符

    -- 检查文件是否存在
    if not force then
        local stat = vim.loop.fs_stat(output_path)
        if stat then
            vim.notify('使用已存在的速查表: ' .. output_path, vim.log.levels.INFO)
            if should_open then
                open_file_cross_platform(output_path)
            end
            return
        end
    end

    -- 收集并转换按键映射
    vim.notify('正在生成快捷键速查表...', vim.log.levels.INFO)
    local shortcuts = collect_keymaps_as_js()

    if #shortcuts == 0 then
        vim.notify('未找到任何带有 $$ 前缀的快捷键映射', vim.log.levels.WARN)
        return
    end

    -- 转换为 JavaScript 数组
    local js_array = shortcuts_to_js_array(shortcuts)

    -- 生成 HTML
    local ok, err = pcall(function()
        generate_html_from_template(js_array, output_path)
    end)

    if not ok then
        vim.notify('生成 HTML 失败: ' .. tostring(err), vim.log.levels.ERROR)
        return
    end

    vim.notify(string.format('成功生成 %d 个快捷键 -> %s', #shortcuts, output_path), vim.log.levels.INFO)

    -- 打开文件
    if should_open then
        open_file_cross_platform(output_path)
    end
end

-- 注册 KeymapCheatsheet 命令
vim.api.nvim_create_user_command('KeymapCheatsheet', function(opts)
    local force = false
    local open_file = true

    -- 解析参数
    if #opts.fargs > 0 then
        local arg = opts.fargs[1]:upper()
        if arg == 'R' then
            force = true
            open_file = false
        elseif arg == 'RO' then
            force = true
            open_file = true
        end
    end

    M.generate_html_cheatsheet({
        force = force,
        open = open_file
    })
end, {
    nargs = '?', -- 0 或 1 个参数
    complete = function()
        return { 'R', 'RO' }
    end,
    desc = '生成并打开快捷键键盘参考 (R=重新生成不打开, RO=重新生成并打开)'
})

-- 设置触发键
vim.keymap.set('n', '<leader>?', M.show_in_vscode, {
    silent = true,
    desc = "显示用户自定义按键映射"
})

-- 可选：添加一个命令
vim.api.nvim_create_user_command('KeymapsUser', M.show_in_vscode, {
    desc = "显示用户自定义按键映射"
})

-- 初始化默认映射记录
vim.defer_fn(function()
    M._init_default_keymaps()
end, 100)

return M
