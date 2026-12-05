# Dotfiles

Neovim configuration. Plugins are installed by the [neovim](../modules/programs/neovim.nix) home module, which also loads these files.

#### [init.lua](./init.lua)
Appended to the generated `init.lua`. Sets leader to space, enables the LSP servers, tab width (4, Java 2), line numbers and the `vscode` colorscheme. Also adds the `mcfunction` filetype with treesitter.

Reload settings: `backupcopy = yes` and no write backup keep file watchers working, `checktime` reloads files changed on disk.

#### [lsp](./lsp/README.md)
One file per language server.

#### [plugin](./plugin/README.md)
One file per plugin setup.


> [!NOTE]
> **[AI:X](https://0rwx.com/)** AI is used to edit this neovim configuration, most is just altered default configuration, everything is tested everyday (I use the config constantly)
