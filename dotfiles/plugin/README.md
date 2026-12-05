# Plugins

One file per plugin. Neovim sources them at startup, in alphabetical order.

#### [blink](./blink.lua)
Completion. `<C-j>`/`<C-k>` select, `<C-l>` and `<Tab>` accept.

#### [bufferline](./bufferline.lua), [lualine](./lualine.lua)
Buffer tabs and status line. Lualine redraws every second and on cursor moves (16 ms limit, about 60 fps) and shows the word count of the selection.

#### [claude](./claude.lua), [opencode](./opencode.lua)
AI terminals in a right-hand snacks window.

| Key | Action |
| --- | --- |
| `<C-,>` | Focus Claude (`<C-,>` in terminal hides it) |
| `<C-.>` | Toggle OpenCode |
| `<C-a>` / `<C-x>` | Ask / select in OpenCode |
| `go` / `goo` | Send range / line to OpenCode |
| `<A-o>` in a picker | Send selected items to OpenCode |

OpenCode keys avoid `<leader>`: terminal mode would delay it while typing. The OpenCode window opens when a session starts executing.

#### [conform](./conform.lua)
Format on save, 15 s timeout (cold `eslint_d` and `prettierd` took about 6.7 s, 5 s skipped the first save), LSP format as fallback.

JS/TS: with an ESLint config, `eslint_d` then `prettierd`. Otherwise `prettierd` if a Prettier config exists, else `oxfmt`.

`eslint_d` runs with a fixed minimal environment (`env -i`) and `ESLINT_D_IDLE=240`. It keys its daemon on the environment, so Neovim and every caller share one warm daemon for 4 hours. Without this, each session started a cold daemon.

#### [keymap](./keymap.lua)
All keymaps. Snacks pickers use `<leader>f` (files), `<leader>s` (search), `<leader>g` (git, GitHub) and `g` (LSP). `<leader>u` toggles. `j`/`k` move by display line. `å ¨ ø æ` are remapped for a Norwegian layout. `h`/`l` wrap lines. `<C-h/j/k/l>` move between tmux panes and splits.

#### [snacks](./snacks.lua)
Picker, explorer, dashboard, notifier and terminal. Scrolling is off.

#### [test](./test.lua), [tmux](./tmux.lua), [misc](./misc.lua)
vim-test in a vertical neovim terminal, tmux navigation, color highlight and markdown rendering.
