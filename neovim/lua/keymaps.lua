local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Jump list back/forward (like <C-o>/<C-i>)
map("n", "<M-h>", "<C-o>", { desc = "Jump back" })
map("n", "<M-l>", "<C-i>", { desc = "Jump forward" })

-- Move between windows with Alt+Shift+hjkl (Alt+arrows are taken by tmux panes)
map("n", "<M-H>", "<C-w>h", { desc = "Window left" })
map("n", "<M-J>", "<C-w>j", { desc = "Window down" })
map("n", "<M-K>", "<C-w>k", { desc = "Window up" })
map("n", "<M-L>", "<C-w>l", { desc = "Window right" })
