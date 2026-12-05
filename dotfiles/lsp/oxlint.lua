return {
	cmd = { "oxlint", "--lsp", "--type-aware", "--import-plugin" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
	},
	root_markers = { ".oxlintrc.json", "package.json", ".git" },
}
