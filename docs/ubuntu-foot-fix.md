# Neovim duplicate Enter/Backspace fix on Ubuntu

## Symptoms

When Neovim was run in foot, one press of **Enter** or **Backspace** was handled twice. The same problem could be reproduced with the Ubuntu-packaged versions of kitty and Alacritty.

The problem had several distinctive properties:

- Input worked normally in the shell and other programs.
- Neovim worked normally in GNOME Terminal.
- It also happened with `nvim --clean`, so it was not caused by a mapping or plugin.
- Starting foot and then manually running `nvim` eventually worked with the workaround below.
- Starting Neovim immediately as the terminal's child from a GNOME keybinding initially still reproduced the problem.

## Cause

The relevant installed versions were:

- Neovim `0.12.4` (`/usr/local/bin/nvim`)
- foot `1.16.2`, from Ubuntu 24.04
- Ubuntu's similarly old kitty and Alacritty packages

Neovim 0.12 negotiates the modern CSI-u/kitty keyboard protocol with terminals. It requests both:

1. unambiguous key encoding; and
2. key event types, including press, repeat, and release events.

Neovim requests those features with:

```text
CSI > 3 u
```

Older releases of foot, kitty, and Alacritty shipped by Ubuntu 24.04 have a compatibility bug in their key-release reporting. In particular, releases of keys such as Enter, Backspace, and Tab can be reported as another key press. Neovim consequently performs the action once on the actual press and again on release.

GNOME Terminal does not negotiate this part of the protocol, which is why Neovim worked there.

This is covered by upstream Neovim reports including:

- [neovim/neovim#31806](https://github.com/neovim/neovim/issues/31806)
- [neovim/neovim#32143](https://github.com/neovim/neovim/issues/32143)
- [neovim/neovim#38871](https://github.com/neovim/neovim/issues/38871)

## Solution

Neovim's CSI-u key disambiguation remains enabled, but key event-type reporting is disabled by changing the active protocol flags from `3` to `1` after startup:

```text
CSI > 1 u
```

The workaround is isolated in [`lua/config/keyboard_protocol.lua`](./lua/config/keyboard_protocol.lua) and loaded from [`init.lua`](./init.lua):

```lua
require("config.keyboard_protocol")
```

The dedicated module contains:

```lua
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
```

The UI check prevents escape sequences from being written during headless Neovim use. The `VimLeavePre` handler restores the previous keyboard-protocol state when Neovim exits normally.

### Why the 250 ms delay is necessary

An initial version sent `CSI > 1 u` directly during `VimEnter`. That worked when foot had already been open and Neovim was launched manually from its shell.

It did not reliably work when a GNOME shortcut created foot and immediately launched Neovim. In that case, terminal initialization and Neovim's protocol query were still in progress. A late terminal response could cause Neovim to enable event reporting after the `VimEnter` workaround, restoring the broken mode.

Deferring the override for 250 ms lets startup negotiation settle and ensures the override is the final protocol change. This resolved both manual and shortcut-based launches.

## Dedicated foot launcher

The configured GNOME shortcuts at the time of writing are:

- **Alt+F**: `footclient -F nvim`
- **Shift+Alt+F**: `foot -F nvim`
- **Alt+G**: `gnome-terminal`

`Alt+F` is the preferred fast Neovim launcher because `footclient` asks an already-running foot server to create the terminal. `Shift+Alt+F` starts a new standalone foot process and is useful as a comparison or fallback.

The shortcuts can be inspected with:

```sh
gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings
```

The Alt+F command specifically can be inspected with:

```sh
gsettings get \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:\
/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/foo-alt-f/ \
  command
```

## Why a foot server was already running

The foot server was not manually configured in the user's home directory. The Ubuntu foot package installed and globally enabled these systemd **user** units:

```text
/usr/lib/systemd/user/foot-server.socket
/usr/lib/systemd/user/foot-server.service
```

They are enabled for graphical user sessions through system-wide links:

```text
/etc/systemd/user/graphical-session.target.wants/foot-server.socket
/etc/systemd/user/graphical-session.target.wants/foot-server.service
```

Therefore systemd starts them automatically as part of the graphical login. They are per-user services, not a machine-wide root daemon.

The socket unit listens at:

```text
/run/user/1000/foot.sock
```

The service runs:

```text
/usr/bin/foot --server=3
```

Here, `3` is the file descriptor inherited from systemd socket activation; it does not mean TCP port 3. The idle server uses little memory and allows `footclient` to create windows without initializing an entirely new terminal process for every shortcut invocation.

Useful inspection commands are:

```sh
systemctl --user status foot-server.socket foot-server.service
systemctl --user is-enabled foot-server.socket foot-server.service
systemctl --user cat foot-server.socket foot-server.service
```

The server can be restarted with:

```sh
systemctl --user restart foot-server.socket foot-server.service
```

It can be stopped for the current login session with:

```sh
systemctl --user stop foot-server.service foot-server.socket
```

Disabling it is unnecessary for the current setup because the fast `footclient` launcher intentionally uses it. If it is disabled, the Alt+F shortcut should instead use standalone foot:

```sh
foot -F nvim
```

## Long-term alternative

The configuration workaround is needed because the Ubuntu 24.04 terminal packages are older than the keyboard-protocol behavior used by Neovim 0.12. Upgrading foot, kitty, or Alacritty to a release that correctly reports event types should remove the underlying terminal bug. After such an upgrade, the workaround can be tested for removal with:

```sh
nvim --clean
```

Until then, the delayed CSI-u override provides a small and targeted compatibility fix while retaining the fast foot server/client setup.
