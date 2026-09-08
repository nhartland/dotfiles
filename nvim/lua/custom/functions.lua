local M = {}

function M.find_project_root()
    local markers = {
        -- Python
        "pyproject.toml",
        "setup.py",
        "requirements.txt",
        "Pipfile",
        "poetry.lock",
        "tox.ini",
        "pytest.ini",
        "pyrightconfig.json",
        ".pylintrc",
        ".python-version",

        -- Lua
        "selene.toml",
        ".luarc.json",
        ".luacheckrc",
        ".nvim.lua",

        -- General Development
        ".git",
        ".editorconfig",
        ".vscode",
        ".idea",
        "Makefile",
        "CMakeLists.txt",
        "Dockerfile",
    }

    return vim.fs.root(0, markers) or vim.fn.getcwd()
end

function M.get_relative_path()
    --- Returns the path of the current buffer relative to the project root.
    local root = M.find_project_root()
    local filepath = vim.fn.expand("%:p") -- Get full file path
    if filepath:sub(1, #root) == root then
        return filepath:sub(#root + 2) -- Return relative path from root
    end
    return filepath -- Fallback to full path if outside the project
end

return M
