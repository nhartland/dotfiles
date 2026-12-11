-- <leader>b runs the current project in a terminal split at the bottom.
-- Each runner keeps its own terminal; pressing <leader>b again restarts it.

local M = {}

function M.register(spec)
    local state = { buf = nil, win = nil }

    local function close()
        if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
            -- Deleting a terminal buffer also stops its job and closes its windows.
            vim.api.nvim_buf_delete(state.buf, { force = true })
        end
        state.buf, state.win = nil, nil
    end

    local function run()
        close()
        local cmd = spec.cmd()
        vim.cmd("botright split | resize 15 | terminal " .. cmd)
        local buf = vim.api.nvim_get_current_buf()
        state.buf, state.win = buf, vim.api.nvim_get_current_win()
        vim.api.nvim_buf_set_name(buf, spec.name .. " Terminal")
        vim.bo[buf].buflisted = true

        vim.api.nvim_create_autocmd("TermClose", {
            buffer = buf,
            once = true,
            callback = function()
                vim.schedule(function()
                    -- Ignore a terminal that close() already replaced.
                    if state.buf == buf then
                        close()
                        vim.notify("[" .. spec.name .. "] closed.")
                    end
                end)
            end,
        })

        vim.notify("[" .. spec.name .. "] Running: " .. cmd)
        if spec.startinsert then
            vim.cmd("startinsert")
        end
    end

    vim.api.nvim_create_autocmd("BufEnter", {
        pattern = spec.pattern,
        callback = function(args)
            if spec.detect() then
                vim.keymap.set("n", "<leader>b", run, { buffer = args.buf, desc = "Run " .. spec.name })
            end
        end,
    })
end

M.register({
    name = "LOVE2D",
    pattern = "*.lua",
    detect = function()
        return vim.fn.findfile("main.lua", ".;") ~= ""
    end,
    cmd = function()
        return "love ."
    end,
})

M.register({
    name = "Poetry",
    pattern = "*.py",
    detect = function()
        return vim.fn.findfile("pyproject.toml", ".;") ~= ""
    end,
    cmd = function()
        return "poetry run python " .. vim.fn.shellescape(vim.fn.expand("%:."))
    end,
    startinsert = true,
})

return M
