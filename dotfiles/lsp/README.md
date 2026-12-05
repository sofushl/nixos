# LSP

One file per server, returned as a `vim.lsp.Config`. Enabled by name in [init.lua](../init.lua).

#### [c](./c.lua)
`clangd`. Adds `:LspClangdSwitchSourceHeader` and `:LspClangdShowSymbolInfo`. Clangd always returns an error for symbol info without a symbol, so errors are ignored.

#### [css](./css.lua)
`provideFormatter` must stay on, or the server cannot format.

#### [eslint](./eslint.lua)
Only attaches in a repo with an ESLint config. Adds `:LspEslintFixAll`. There is no fix on save here: [conform](../plugin/conform.lua) runs `eslint_d` instead, so fixes are not applied twice.

#### [go](./go.lua)
`gopls`. On save: organize imports, then format.

#### [lua](./lua.lua)
`lua-language-server` with LuaJIT and the Neovim runtime as library. Skipped when the project has its own `.luarc.json`. Using all of `runtimepath` as library is slow and breaks when editing this config (see [nvim-lspconfig#3189](https://github.com/neovim/nvim-lspconfig/issues/3189)).

#### [oxlint](./oxlint.lua)
Runs `source.fixAll` synchronously before each save, so the write includes the fixes. It asks the server only when the buffer has diagnostics. Also available as `:LspOxlintFixAll`. Without an oxlint config the root is the file's directory.

#### [tailwind](./tailwind.lua)
Needs a Tailwind or PostCSS config, or `index.css`. Rust is mapped to `html` for class completion.

#### [typescript](./typescript.lua)
`tsc --lsp`. Adds `:LspTypescriptSourceAction`. Auto-imports from `package.json` and import updates on file move are off.

#### Others
`asm`, `html`, `java`, `json`, `kotlin`, `markdown`, `mcfunction`, `nix`, `python`, `rust`, `tinymist`, `xml` and `yaml` only set `cmd`, filetypes and root markers.
