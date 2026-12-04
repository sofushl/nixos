require("conform").setup({
	formatters = {
		topcoat = {
			command = "topcoat",
			args = { "fmt", "--stdin" },
		},
		ktfmt = { prepend_args = { "--kotlinlang-style" } },
	},
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "black", "isort" },
		rust = { "rustfmt", "topcoat" },
		javascript = { "prettierd" },
		typescript = { "prettierd" },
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
		timeout_ms = 5000,
		lsp_format = "fallback",
	},
})
