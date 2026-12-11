return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
        -- On the main branch, setup() no longer takes ensure_installed; install()
        -- is async and skips parsers that are already present.
        require("nvim-treesitter").install({
            "python",
            "markdown",
            "markdown_inline",
            "bash",
            "yaml",
            "lua",
            "vimdoc",
            "latex",
            "html",
            "css",
            "javascript",
            "mermaid",
            "typescript",
            "sql",
        })
        vim.api.nvim_create_autocmd("FileType", {
            callback = function()
                pcall(vim.treesitter.start)
            end,
        })
    end,
}
