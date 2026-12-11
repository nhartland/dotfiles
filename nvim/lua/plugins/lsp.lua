-- LSP Plugins
return {
    { "mason-org/mason.nvim", opts = {} },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        event = "VeryLazy",
        config = function()
            -- Ensure the servers and tools above are installed
            local ensure_installed = {
                "ty",
                "basedpyright",
                "lua-language-server",
                "bash-language-server",
                "prettier",
                "ruff",
                "sqlfluff",
                "sqlls",
                "yaml-language-server",
                "dockerfile-language-server",
                "markdown-oxide",
            }
            require("mason-tool-installer").setup({ ensure_installed = ensure_installed })
        end
    },
}
