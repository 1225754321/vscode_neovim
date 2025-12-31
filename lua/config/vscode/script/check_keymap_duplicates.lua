--[[
  VSCode Neovim: 快捷键重复检测工具

  功能描述：递归扫描整个配置目录，检测重复的按键映射

  命令：
  | 命令        | 功能描述                  |
  |-------------|--------------------------|
  | :KeymapScan | 扫描并显示重复的快捷键映射 |

  特性：
  - 递归扫描所有 .lua 文件
  - 支持跨行映射检测
  - 显示映射来源文件和行号
  - 统计总映射数和重复组数
  - 性能优化：使用二分查找、单次状态机、缓存机制
]]
-- 高级按键映射检测器
local KeymapScanner = {}

-- 缓存配置路径，避免重复调用
local CONFIG_DIR = nil

-- 二分查找行号（O(log n)）
local function find_line_by_offset(line_offsets, pos)
    local low, high = 1, #line_offsets
    while low <= high do
        local mid = math.floor((low + high) / 2)
        if line_offsets[mid] > pos then
            high = mid - 1
        elseif mid == #line_offsets or line_offsets[mid + 1] > pos then
            return mid
        else
            low = mid + 1
        end
    end
    return #line_offsets
end

-- 优化的注释移除：使用单次状态机（O(n)）
local function remove_comments(content)
    local result = {}
    local i = 1
    local len = #content
    local in_block_comment = false
    local in_string = false
    local string_char = nil
    local escape_next = false
    
    while i <= len do
        local c = content:sub(i, i)
        local next_c = content:sub(i + 1, i + 1)
        
        -- 处理转义字符
        if escape_next then
            table.insert(result, c)
            escape_next = false
            i = i + 1
            goto continue
        end
        
        if c == "\\" and in_string then
            table.insert(result, c)
            escape_next = true
            i = i + 1
            goto continue
        end
        
        -- 处理字符串
        if (c == "'" or c == '"') and not in_block_comment then
            if not in_string then
                in_string = true
                string_char = c
                table.insert(result, c)
            elseif c == string_char then
                in_string = false
                string_char = nil
                table.insert(result, c)
            else
                table.insert(result, c)
            end
            i = i + 1
            goto continue
        end
        
        -- 处理块注释 --[[ ... ]]
        if c == "-" and next_c == "-" and not in_string and not in_block_comment then
            local block_start = content:sub(i, i + 3)
            if block_start == "--[[" then
                in_block_comment = true
                i = i + 4
                goto continue
            end
        end
        
        if in_block_comment then
            if c == "]" and next_c == "]" then
                in_block_comment = false
                i = i + 2
                goto continue
            end
            i = i + 1
            goto continue
        end
        
        -- 处理单行注释 --
        if c == "-" and next_c == "-" and not in_string then
            -- 跳过到行尾
            while i <= len and content:sub(i, i) ~= "\n" do
                i = i + 1
            end
            goto continue
        end
        
        table.insert(result, c)
        i = i + 1
        
        ::continue::
    end
    
    return table.concat(result)
end

function KeymapScanner.scan_for_duplicates()
    -- 初始化缓存的配置路径
    if not CONFIG_DIR then
        CONFIG_DIR = vim.fn.stdpath('config')
    end
    
    print("开始扫描: " .. CONFIG_DIR)
    
    -- 收集所有映射
    local map_db = {}
    local duplicates = {}
    
    -- 预先获取要跳过的模式
    local skip_patterns = {"^%.", "node_modules", "%.git"}
    
    -- 递归扫描函数
    local function scan_dir(dir)
        local handle = vim.loop.fs_scandir(dir)
        if not handle then
            return
        end
        while true do
            local name, ftype = vim.loop.fs_scandir_next(handle)
            if not name then
                break
            end
            
            -- 快速跳过不需要的目录和文件
            local skip = false
            for _, pattern in ipairs(skip_patterns) do
                if name:match(pattern) then
                    skip = true
                    break
                end
            end
            if skip then
                goto continue
            end
            
            local full_path = dir .. '/' .. name
            if ftype == 'directory' then
                scan_dir(full_path)
            elseif ftype == 'file' and name:match("%.lua$") then
                KeymapScanner.analyze_file(full_path, map_db, duplicates)
            end
            ::continue::
        end
    end
    
    -- 开始扫描
    scan_dir(CONFIG_DIR)
    
    -- 输出结果
    KeymapScanner.print_results(map_db, duplicates)
end

function KeymapScanner.analyze_file(filepath, map_db, duplicates)
    -- 读取文件
    local lines = vim.fn.readfile(filepath)
    
    -- 计算行偏移量（优化：避免重复调用 #line_offsets）
    local line_offsets = {1}
    local current_len = 1
    local line_count = #lines
    for i = 1, line_count do
        current_len = current_len + #lines[i] + 1
        line_offsets[i + 1] = current_len
    end
    
    -- 拼接内容
    local content = table.concat(lines, '\n')
    
    -- 移除注释，避免检测到注释中的代码
    content = remove_comments(content)
    
    -- 正则表达式：匹配 vim.keymap.set 调用
    -- 使用 [\s\S]- 匹配跨行内容
    local pattern = "vim%.keymap%.set%s*%(%s*['\"]([niovxstc])['\"]%s*,%s*['\"]([^'\"]+)['\"]%s*,[\\s\\S]-([^)]-)%)"
    local start_idx = 1
    
    -- 预计算相对路径基础
    local rel_path_base = CONFIG_DIR .. "/"
    
    while true do
        local s, e, mode, lhs, opts_str = content:find(pattern, start_idx)
        if not s then
            break
        end
        
        -- 提取描述
        local desc = "无描述"
        if opts_str then
            local desc_match = opts_str:match("desc%s*=%s*['\"]([^'\"]+)['\"]")
            if desc_match then
                desc = desc_match
            end
        end
        
        -- 使用二分查找行号（O(log n)）
        local line_num = find_line_by_offset(line_offsets, s)
        
        local key = mode .. ":" .. lhs
        local map_info = {
            mode = mode,
            lhs = lhs,
            desc = desc,
            file = filepath:gsub(rel_path_base, ""),
            full_path = filepath,
            line = line_num
        }
        
        if not map_db[key] then
            map_db[key] = {}
        end
        table.insert(map_db[key], map_info)
        
        if #map_db[key] > 1 and not duplicates[key] then
            duplicates[key] = map_db[key]
        end
        
        start_idx = e + 1
    end
end

function KeymapScanner.print_results(map_db, duplicates)
    print("\n🔍 按键映射扫描报告")
    print("=" .. string.rep("=", 60))
    
    -- 统计信息
    local total_maps = 0
    local unique_maps = 0
    for _, maps in pairs(map_db) do
        total_maps = total_maps + #maps
        unique_maps = unique_maps + 1
    end
    
    print("配置目录: " .. CONFIG_DIR)
    print("总映射数: " .. total_maps)
    print("唯一映射: " .. unique_maps)
    print("重复映射组: " .. #vim.tbl_keys(duplicates))
    
    if next(duplicates) == nil then
        print("\n✅ 没有发现重复按键映射")
    else
        print("\n⚠️  重复的按键映射:")
        print("-" .. string.rep("-", 60))
        for key, maps in pairs(duplicates) do
            local mode, lhs = key:match("^(.-):(.*)$")
            print(string.format("\n[%s] %s (出现 %d 次):", mode, lhs, #maps))
            for i, map in ipairs(maps) do
                print(string.format("  %d. %s", i, map.desc))
                print("      文件: " .. map.file .. ":" .. map.line)
            end
        end
    end
    print("\n" .. string.rep("=", 60))
end

-- 创建命令
vim.api.nvim_create_user_command('KeymapScan', KeymapScanner.scan_for_duplicates, {})
