vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.lazy")
require("config.keyboard_protocol")
require("config.whitespace")

vim.keymap.set({ "n", "i", "v", "x", "s", "o", "c", "t" }, "<F11>", "<Cmd>write<CR>", { desc = "Save current file" })
