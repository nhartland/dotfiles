local M = {}

local colorscheme_dir = vim.fn.expand("~/.config/nvim/colorschemes/")
local kitty_path = vim.fn.expand("~/.config/kitty/current-theme.conf")
local colorscheme_save_path = vim.fn.expand("~/.config/.base16_theme")

-- Used when no colorscheme has been chosen on this machine yet.
local default_colorscheme = "everforest-hardest"

-- Base16 key for each of the 16 ANSI colours (index 1 here is ANSI colour 0).
-- Shared by kitty and nvim's :terminal so the two always agree.
local ansi = {
    "base00", "base08", "base0B", "base0A", "base0D", "base0E", "base0C", "base05", -- normal
    "base03", "base09", "base01", "base02", "base04", "base06", "base0F", "base07", -- bright
}

-- Non-ANSI kitty colours.
local kitty_special = {
    { "background",           "base00" },
    { "foreground",           "base05" },
    { "selection_background", "base05" },
    { "selection_foreground", "base00" },
    { "url_color",            "base04" },
    { "cursor",               "base05" },
    { "cursor_text_color",    "base00" },
}

-- List the available colorscheme names (files in colorscheme_dir).
function M.get_colorschemes()
    local names = {}
    for name, type in vim.fs.dir(colorscheme_dir) do
        if type == "file" and name:match("%.lua$") then
            table.insert(names, (name:gsub("%.lua$", "")))
        end
    end
    table.sort(names)
    return names
end

local function read_saved_name()
    local file = io.open(colorscheme_save_path, "r")
    if not file then
        return default_colorscheme
    end
    local name = file:read("*l")
    file:close()
    return (name and name ~= "") and name or default_colorscheme
end

local function save_name(name)
    local file = io.open(colorscheme_save_path, "w")
    if not file then
        vim.notify("Failed to save colorscheme", vim.log.levels.ERROR)
        return
    end
    file:write(name)
    file:close()
end

local function load_colorscheme(name)
    local ok, colors = pcall(dofile, colorscheme_dir .. name .. ".lua")
    if not ok then
        vim.notify("Failed to load colorscheme '" .. name .. "': " .. tostring(colors), vim.log.levels.ERROR)
        return nil
    end
    if type(colors) ~= "table" then
        vim.notify("Colorscheme '" .. name .. "' did not return a table.", vim.log.levels.ERROR)
        return nil
    end
    return colors
end

-- The colour table currently in use (loaded once at startup).
function M.get_active_color_table()
    return M.current_colors or load_colorscheme(read_saved_name()) or {}
end

local function apply_nvim_colorscheme(colors)
    local hi = setmetatable({}, {
        __newindex = function(_, hlgroup, args)
            if type(args) == "string" then
                vim.api.nvim_set_hl(0, hlgroup, { link = args })
                return
            end
            local val = { fg = args.guifg, bg = args.guibg, sp = args.guisp }
            for attr in (args.gui or ""):gmatch("[^,]+") do
                if attr ~= "none" then
                    val[attr] = true
                end
            end
            vim.api.nvim_set_hl(0, hlgroup, val)
        end,
    })

    -- Standard Highlight Groups
    hi.Normal      = { guifg = colors.base05, guibg = colors.base00 }
    hi.Bold        = { gui = "bold" }
    hi.Italic      = { gui = "italic" }
    hi.Underlined  = { guifg = colors.base05, gui = "underline" }
    hi.Error       = { guifg = colors.base08, guibg = colors.base00 }
    hi.Comment     = { guifg = colors.base03, gui = "italic" }
    hi.Keyword     = { guifg = colors.base0E, gui = "bold" }
    hi.String      = { guifg = colors.base0B }
    hi.Function    = { guifg = colors.base0D, gui = "bold" }
    hi.Type        = { guifg = colors.base0A }
    hi.Identifier  = { guifg = colors.base05 }
    hi.Number      = { guifg = colors.base09 }
    hi.Parameter   = { guifg = colors.base07 }
    hi.Special     = { guifg = colors.base0C }
    hi.NormalFloat = { guibg = colors.base01 }
    -- Custom
    hi.ItemMatch   = { guifg = colors.base0D }

    -- Treesitter Groups (Link to Standard Syntax Groups)
    hi["@comment"]   = "Comment"
    hi["@keyword"]   = "Keyword"
    hi["@string"]    = "String"
    hi["@function"]  = "Function"
    hi["@type"]      = "Type"
    hi["@variable"]  = "Identifier"
    hi["@number"]    = "Number"
    hi["@boolean"]   = "Number"
    hi["@operator"]  = "Keyword"
    hi["@field"]     = "Identifier"
    hi["@property"]  = "Identifier"
    hi["@parameter"] = "Parameter"
    hi["@constant"]  = "Parameter"
    hi["@namespace"] = "Identifier"

    -- nvim-cmp integration
    hi.CmpBorder        = { guifg = colors.base04, guibg = colors.base01 }
    hi.Pmenu            = { guifg = colors.base05, guibg = colors.base01 }
    hi.PmenuSel         = { guifg = colors.base00, guibg = colors.base0D, gui = "bold" }
    hi.PmenuThumb       = { guibg = colors.base04 }
    hi.CmpDocBorder     = { guifg = colors.base04, guibg = colors.base00 }
    hi.CmpGhostText     = { guifg = colors.base03, gui = "italic" }
    hi.CmpItemAbbrMatch = "ItemMatch"
    hi.CmpItemKind      = { guifg = colors.base0E }
    hi.CmpItemMenu      = { guifg = colors.base03 }

    -- blink.cmp integration
    hi.BlinkCmpMenu                         = "Pmenu"
    hi.BlinkCmpMenuBorder                   = "CmpBorder"
    hi.BlinkCmpMenuSelection                = "PmenuSel"
    hi.BlinkCmpScrollBarThumb               = "PmenuThumb"
    hi.BlinkCmpScrollBarGutter              = { guibg = colors.base02 }
    hi.BlinkCmpLabel                        = "Pmenu"
    hi.BlinkCmpLabelDeprecated              = "CmpItemMenu"
    hi.BlinkCmpLabelMatch                   = "ItemMatch"
    hi.BlinkCmpLabelDetail                  = "CmpItemMenu"
    hi.BlinkCmpLabelDescription             = "CmpItemMenu"
    hi.BlinkCmpKind                         = "CmpItemKind"
    -- hi.BlinkCmpKind<kind> would be specific, e.g., hi.BlinkCmpKindCopilot = { guifg = colors.base0D, gui = "bold" } (already defined)
    hi.BlinkCmpSource                       = "CmpItemMenu"
    hi.BlinkCmpGhostText                    = "CmpGhostText" -- Or NonText: { guifg = colors.base03 }
    hi.BlinkCmpDoc                          = "NormalFloat"  -- { guifg = colors.base05, guibg = colors.base01 }
    hi.BlinkCmpDocBorder                    = "NormalFloat"
    hi.BlinkCmpDocSeparator                 = "NormalFloat"
    hi.BlinkCmpDocCursorLine                = "Visual"
    hi.BlinkCmpSignatureHelp                = "NormalFloat"
    hi.BlinkCmpSignatureHelpBorder          = "NormalFloat"
    hi.BlinkCmpSignatureHelpActiveParameter = "LspSignatureActiveParameter"

    -- Telescope Groups
    hi.TelescopePromptPrefix = { guifg = colors.base0D }

    -- nvim :terminal colours
    for i, key in ipairs(ansi) do
        vim.g["terminal_color_" .. (i - 1)] = colors[key]
    end

    -- Expose base16 globals (lualine's base16 theme reads these)
    for i = 0, 15 do
        local key = string.format("base%02X", i)
        if not colors[key] then
            vim.notify("Missing color key: " .. key, vim.log.levels.ERROR)
        end
        vim.g[string.format("base16_gui%02X", i)] = colors[key]
    end
end

local function write_kitty_config(colors, name)
    local lines = { "# Base16 " .. name .. " - kitty color config" }
    for _, pair in ipairs(kitty_special) do
        table.insert(lines, pair[1] .. " " .. colors[pair[2]])
    end
    for i, key in ipairs(ansi) do
        if i == 1 then table.insert(lines, "# normal") end
        if i == 9 then table.insert(lines, "# bright") end
        table.insert(lines, "color" .. (i - 1) .. " " .. colors[key])
    end

    local file = io.open(kitty_path, "w")
    if not file then
        vim.notify("Failed to write Kitty config", vim.log.levels.ERROR)
        return
    end
    file:write(table.concat(lines, "\n") .. "\n")
    file:close()
end

-- Apply a colorscheme to nvim only: highlights, :terminal colours and globals.
local function apply(name)
    local colors = load_colorscheme(name)
    if not colors then
        return nil
    end
    M.current_colors = colors
    apply_nvim_colorscheme(colors)
    vim.g.colors_name = colors.colors_name or name
    vim.api.nvim_exec_autocmds("ColorScheme", { pattern = vim.g.colors_name })
    return colors
end

-- Switch colorscheme everywhere: nvim, kitty (file + live windows), and persist it.
function M.set_colorscheme(name)
    local colors = apply(name)
    if not colors then
        return
    end
    write_kitty_config(colors, name)
    save_name(name)
    vim.system({ "kitten", "@", "set-colors", "--all", "-c", kitty_path })

    -- Reload lualine if already loaded to refresh colourscheme
    if package.loaded["lazy"] and package.loaded["lualine"] then
        require("lazy.core.loader").reload("lualine.nvim")
    end
end

-- On startup only nvim needs theming; kitty already has the saved theme.
apply(read_saved_name())

return M
