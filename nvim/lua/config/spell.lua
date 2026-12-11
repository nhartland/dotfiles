vim.api.nvim_create_autocmd("FileType", {
    pattern = { "markdown", "text", "gitcommit" },
    callback = function()
        vim.opt_local.spell = true                                     -- Enable spellcheck
        vim.opt_local.spelllang = "en_gb"                              -- Use British English
        vim.opt_local.spellfile = "~/.config/nvim/spell/en.utf-8.add" -- Custom spellfile
    end
})
