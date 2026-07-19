# Neovim cheatsheet

Useful built-in commands and personal keybindings available in this configuration.
Basic movement, mode switching, and ordinary save/quit commands are omitted.

## Commenting

| Command | Action |
| --- | --- |
| `gcc` | Toggle the comment on the current line |
| `gc{motion}` | Toggle comments over a motion, e.g. `gcip` for a paragraph |
| Visual selection, then `gc` | Toggle comments on the selected lines |

## Editing

| Command | Action |
| --- | --- |
| `ciw` / `caw` | Replace a word / a word plus surrounding whitespace |
| `ci"`, `ci'`, `ci(` | Replace text inside quotes or parentheses |
| `di{` / `da{` | Delete inside / around a brace-delimited block |
| `vit` / `cit` | Select / replace inside an HTML or XML tag |
| `.` | Repeat the last change |
| `&` / `g&` | Repeat the last substitution on the current line / all lines |
| `J` / `gJ` | Join lines with / without inserting spaces |
| `g~{motion}` | Toggle letter case over a motion; `g~iw` toggles a word |
| `gu{motion}` / `gU{motion}` | Convert text to lowercase / uppercase |
| `xp` | Transpose the character under the cursor with the next one |
| `ddp` / `ddkP` | Move the current line down / up |
| `]p` / `[p` | Paste below / above and match the surrounding indentation |
| `"0p` | Paste the most recently yanked text, ignoring later deletions |
| `"_d{motion}` | Delete without overwriting a register |
| `q{register}` … `q` | Record a macro; replay it with `@{register}` or `@@` |

## Searching and replacing

| Command | Action |
| --- | --- |
| `*` / `#` | Search forward / backward for the word under the cursor |
| `g*` / `g#` | Search for the cursor word without requiring whole-word matches |
| `gn` / `gN` | Select the next / previous search match; use `cgn` for repeatable replacement |
| `:%s/old/new/gc` | Replace throughout the buffer, confirming each match |
| `:%s//new/g` | Replace every match of the current search pattern |
| `:noh` | Clear search highlighting |
| `q/` / `q:` | Open editable search / command history |

## Navigation

| Command | Action |
| --- | --- |
| `Ctrl-o` / `Ctrl-i` | Move backward / forward through the jump list |
| `g;` / `g,` | Move backward / forward through recent change locations |
| `'.` / `` `. `` | Jump to the line / exact position of the last change |
| `gf` | Open the file path under the cursor |
| `Ctrl-^` | Switch to the alternate buffer |
| `]m` / `[m` | Jump to the next / previous method or function start |
| `]d` / `[d` | Jump to the next / previous diagnostic |
| `Ctrl-w p` | Return to the previously focused window |
| `Ctrl-w =` | Equalize window sizes |
| `Ctrl-w T` | Move the current window into a new tab |

## Marks and registers

| Command | Action |
| --- | --- |
| `m{a-z}` | Set a file-local mark |
| `'{mark}` / `` `{mark} `` | Jump to a mark's line / exact position |
| `:marks` | List marks |
| `:registers` | Inspect register contents |
| `"+y` / `"+p` | Yank to / paste from the system clipboard |

## Buffer and command-line operations

| Command | Action |
| --- | --- |
| `:e %:h/` | Start editing a file relative to the current file's directory |
| `:saveas {path}` | Save the buffer under another path and continue editing it |
| `:earlier {time}` / `:later {time}` | Travel through undo history, e.g. `:earlier 5m` |
| `:undolist` | Inspect undo-tree leaves |
| `:copen` / `:cnext` / `:cprev` | Open and navigate the quickfix list |
| `:lopen` / `:lnext` / `:lprev` | Open and navigate the window-local location list |

## Personal mappings

| Command | Action |
| --- | --- |
| `<leader>w` | Remove trailing spaces and tabs from the current buffer |
| `<F11>` | Save the current file from any mode |
