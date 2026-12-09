-- Leaders must be set before any plugin reads them.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- nvim-tree replaces netrw; must be disabled before nvim-tree loads.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("options")
require("keymaps")
require("plugins")
require("lsp")
