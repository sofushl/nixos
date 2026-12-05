local eslint_configs = {
	".eslintrc",
	".eslintrc.js",
	".eslintrc.cjs",
	".eslintrc.json",
	".eslintrc.yml",
	".eslintrc.yaml",
	"eslint.config.js",
	"eslint.config.mjs",
	"eslint.config.cjs",
	"eslint.config.ts",
	"eslint.config.mts",
	"eslint.config.cts",
}

-- In repos with an ESLint config: run eslint_d fixes, then prettierd.
-- Elsewhere: prettierd if a Prettier config exists, else oxfmt.
local function js_ts_formatters(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr)
	if vim.fs.find(eslint_configs, { path = name, upward = true })[1] then
		return { "eslint_d", "prettierd" }
	end
	return { "prettierd", "oxfmt", stop_after_first = true }
end

require("conform").setup({
	formatters = {
		topcoat = {
			command = "topcoat",
			args = { "fmt", "--stdin" },
		},
		ktfmt = { prepend_args = { "--kotlinlang-style" } },
		oxfmt = {
			command = "oxfmt",
			args = { "--stdin-filepath", "$FILENAME" },
			stdin = true,
		},
		prettierd = { require_cwd = true },
	},
	formatters_by_ft = {
		javascript = js_ts_formatters,
		javascriptreact = js_ts_formatters,
		typescript = js_ts_formatters,
		typescriptreact = js_ts_formatters,
		lua = { "stylua" },
		python = { "black", "isort" },
		rust = { "rustfmt", "topcoat" },
		json = { "prettierd" },
		markdown = { "prettierd" },
		nix = { "nixfmt" },
		kdl = { "kdlfmt" },
		yaml = { "yamlfmt" },
		typst = { "typstyle" },
		go = { "gofmt" },
		kotlin = { "ktfmt" },
	},
	format_on_save = {
		-- Cold eslint_d/prettierd starts took ~6.7s on this machine; 5000 skipped the first save.
		timeout_ms = 15000,
		lsp_format = "fallback",
	},
})
