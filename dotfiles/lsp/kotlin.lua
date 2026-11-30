return {
	cmd = { "kotlin-language-server" },
	filetypes = { "kotlin" },
	root_markers = { "settings.gradle.kts", "settings.gradle", "pom.xml", ".git" },
	init_options = {
		storagePath = vim.fn.stdpath("cache") .. "/kotlin-language-server",
	},
	on_attach = function(client)
		client.server_capabilities.documentFormattingProvider = false
		client.server_capabilities.documentRangeFormattingProvider = false
	end,
}
