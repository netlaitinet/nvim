require("config.lazy")
require("config.keyboard_protocol")

vim.keymap.set({ "n", "i", "v", "x", "s", "o", "c", "t" }, "<F11>", "<Cmd>write<CR>", { desc = "Save current file" })
