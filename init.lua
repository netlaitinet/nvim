vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Never ask the terminal to ring its audible bell.
vim.opt.belloff = "all"

-- Use the system clipboard for the unnamed register, so ordinary yanks can
-- be pasted outside Neovim (and ordinary puts can use copied system text).
vim.opt.clipboard:append("unnamedplus")

require("config.lazy")
require("config.keyboard_protocol")
require("config.whitespace")
require("toy_float").setup()

-- Match Emacs: create missing parent directories when saving a file.
vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(event)
    vim.fn.mkdir(vim.fn.fnamemodify(event.match, ":p:h"), "p")
  end,
})

vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = "*.ino",
  callback = function(event)
    local sketch = vim.fn.fnamemodify(event.match, ":p:h") .. "/sketch.yaml"
    if vim.fn.filereadable(sketch) == 0 then
      vim.fn.writefile({ "default_fqbn: arduino:avr:uno" }, sketch)
    end
  end,
})

vim.keymap.set("i", "<C-a>", "<C-o>0", { desc = "Move to beginning of line" })
vim.keymap.set("i", "<C-e>", "<C-o>$", { desc = "Move to end of line" })
vim.keymap.set("i", "<A-BS>", "<C-w>", { desc = "Delete previous word" })
vim.keymap.set("n", "<A-;>", "gccj", { desc = "Toggle comment and move down" })
vim.keymap.set("n", "<leader>m", function()
  local origin = vim.api.nvim_get_current_win()
  local transcript = vim.fn.tempname()

  vim.cmd("botright new")
  local terminal = vim.api.nvim_get_current_buf()
  vim.fn.termopen(
    string.format("/home/prototype/.nix-profile/bin/whisper-mic > %s", vim.fn.shellescape(transcript)),
    {
      on_exit = function()
        vim.schedule(function()
          local lines = vim.fn.readfile(transcript)
          vim.fn.delete(transcript)
          vim.api.nvim_buf_delete(terminal, { force = true })

          if vim.api.nvim_win_is_valid(origin) and #lines > 0 then
            vim.api.nvim_set_current_win(origin)
            vim.api.nvim_put(lines, "c", true, true)
          end
        end)
      end,
    }
  )
  vim.cmd("startinsert")
end, { desc = "Transcribe and paste" })

vim.keymap.set("n", "<leader>t", function()
  local directory = vim.fn.getcwd()

  if vim.bo.filetype == "oil" then
    directory = require("oil").get_current_dir() or directory
  else
    local filename = vim.api.nvim_buf_get_name(0)
    if filename ~= "" then
      directory = vim.fn.fnamemodify(filename, ":p:h")
    end
  end

  vim.fn.jobstart({
    "footclient",
    "--no-wait",
    "--working-directory", directory,
    "--title", "Neovim terminal: " .. directory,
    "--window-size-chars", "90x25",
  }, { detach = true })
end, { desc = "Open terminal in current directory" })

vim.keymap.set({ "n", "i", "v", "x", "s", "o", "c", "t" }, "<F11>", "<Cmd>write<CR>", { desc = "Save current file" })
