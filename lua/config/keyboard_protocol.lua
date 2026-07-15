-- Neovim 0.12 requests key-release events from terminals. The versions of
-- foot, kitty, and Alacritty packaged by Ubuntu 24.04 incorrectly report
-- Enter/Backspace/Tab releases as additional presses. Keep CSI-u key
-- disambiguation, but turn off event-type reporting after TUI startup.
local keyboard_protocol = vim.api.nvim_create_augroup("keyboard_protocol_ubuntu", { clear = true })
local keyboard_protocol_overridden = false

vim.api.nvim_create_autocmd("VimEnter", {
  group = keyboard_protocol,
  callback = function()
    -- A newly-created terminal can answer Neovim's protocol query after
    -- VimEnter. Defer this so our setting wins that startup race.
    vim.defer_fn(function()
      if #vim.api.nvim_list_uis() > 0 then
        io.stdout:write("\027[>1u")
        keyboard_protocol_overridden = true
      end
    end, 250)
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = keyboard_protocol,
  callback = function()
    if keyboard_protocol_overridden and #vim.api.nvim_list_uis() > 0 then
      io.stdout:write("\027[<1u")
    end
  end,
})
