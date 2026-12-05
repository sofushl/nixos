-- Apply oxlint's source.fixAll edits synchronously before each save.
-- Only asks the server when the buffer has oxlint diagnostics, so clean files save without a round trip.
local function fix_all(client, bufnr)
	if not client.server_capabilities.codeActionProvider then
		return
	end
	-- Any diagnostic in the buffer means there may be something to fix (oxlint publishes its own).
	if #vim.diagnostic.get(bufnr) == 0 then
		return
	end
	local last = vim.api.nvim_buf_line_count(bufnr) - 1
	local last_line = vim.api.nvim_buf_get_lines(bufnr, last, last + 1, false)[1] or ""
	local uri = vim.uri_from_bufnr(bufnr)
	local params = {
		textDocument = { uri = uri },
		range = {
			start = { line = 0, character = 0 },
			["end"] = { line = last, character = #last_line },
		},
		context = { only = { "source.fixAll" }, diagnostics = {} },
	}
	local res = client:request_sync("textDocument/codeAction", params, 3000, bufnr)
	for _, action in ipairs(res and res.result or {}) do
		local edits = action.edit and action.edit.changes and action.edit.changes[uri]
		if edits then
			-- Applied synchronously so the write that follows includes the fixes.
			vim.lsp.util.apply_text_edits(edits, bufnr, client.offset_encoding)
		end
	end
end

return {
	cmd = { "oxlint", "--lsp", "--type-aware", "--import-plugin" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
	},
	on_attach = function(client, bufnr)
		vim.api.nvim_buf_create_user_command(bufnr, "LspOxlintFixAll", function()
			fix_all(client, bufnr)
		end, {})

		local group = vim.api.nvim_create_augroup("OxlintFixAll_" .. bufnr, { clear = true })
		vim.api.nvim_create_autocmd("BufWritePre", {
			group = group,
			buffer = bufnr,
			callback = function()
				fix_all(client, bufnr)
			end,
		})
	end,
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local found = vim.fs.find({ ".oxlintrc.json", ".oxlintrc.jsonc" }, { path = fname, upward = true })[1]
		if found then
			on_dir(vim.fs.dirname(found))
		else
			-- No oxlint config: use the file's directory (or cwd for unnamed buffers).
			on_dir(fname ~= "" and vim.fs.dirname(fname) or vim.fn.getcwd())
		end
	end,
}
