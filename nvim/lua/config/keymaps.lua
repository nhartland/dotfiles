-- lua/keymaps.lua

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Open diagnostic float
vim.keymap.set("n", "<leader>hd", vim.diagnostic.open_float)

-- Escape maps to exit terminal mode
vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]])

-- Remap j/k for visual lines
vim.keymap.set("n", "j", "gj", { noremap = true, silent = true })
vim.keymap.set("n", "k", "gk", { noremap = true, silent = true })
