local function trim_trailing_whitespace()
  local view = vim.fn.winsaveview()
  vim.cmd([[keeppatterns %s/[ \t]\+$//e]])
  vim.fn.winrestview(view)
end

vim.keymap.set("n", "<leader>w", trim_trailing_whitespace, {
  desc = "Remove trailing whitespace",
})
