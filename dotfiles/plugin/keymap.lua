local map = vim.keymap.set
local Snacks = require("snacks")

local function pick(lhs, name, desc, opts, mode)
	map(mode or "n", lhs, function()
		Snacks.picker[name](opts)
	end, { desc = desc })
end

map({ "n", "v" }, "q", "<cmd>Yazi<CR>")
map({ "n", "v" }, "<C-S-Q>", "<cmd>qa<CR>")

vim.opt.whichwrap:append("h,l")
vim.opt.virtualedit = "onemore"

map({ "n", "x" }, "j", function()
	return vim.v.count == 0 and "gj" or "j"
end, { expr = true })
map({ "n", "x" }, "k", function()
	return vim.v.count == 0 and "gk" or "k"
end, { expr = true })

map({ "n", "v", "x" }, "å", "{")
map({ "n", "v", "x" }, "¨", "}")
map({ "n", "v", "x" }, "ø", ":")
map({ "n", "v", "x" }, "æ", '"')

map({ "n", "v", "x" }, "<leader>k", "<cmd>vsplit<CR>")
map({ "n", "v", "x" }, "<leader>j", "<cmd>split<CR>")

map("n", "<leader>h", "<Cmd>BufferLineCyclePrev<CR>")
map("n", "<leader>l", "<Cmd>BufferLineCycleNext<CR>")

map("n", "gs", vim.lsp.buf.hover)
map("n", "gh", vim.diagnostic.open_float)

map({ "n", "x" }, "<C-,>", "<cmd>ClaudeCodeFocus<cr>", { desc = "Claude" })
map({ "n", "x" }, "<leader>,", "<cmd>ClaudeCodeFocus<cr>", { desc = "Claude" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>", { desc = "Resume" })
map("n", "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", { desc = "Model" })
map("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Add buffer" })
map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Send selection" })
map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Accept diff" })
map("n", "<leader>ax", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Deny diff" })

local tmux = require("tmux")
local directions = { h = tmux.move_left, j = tmux.move_bottom, k = tmux.move_top, l = tmux.move_right }

for key, move in pairs(directions) do
	local lhs = "<C-" .. key .. ">"
	map({ "n", "x" }, lhs, move)
	map({ "i", "t" }, lhs, function()
		vim.cmd("stopinsert")
		move()
	end)
end

map("n", "<leader>tt", "<cmd>TestNearest<cr>", { desc = "Test nearest" })
map("n", "<leader>tf", "<cmd>TestFile<cr>", { desc = "Test file" })
map("n", "<leader>ts", "<cmd>TestSuite<cr>", { desc = "Test suite" })
map("n", "<leader>tl", "<cmd>TestLast<cr>", { desc = "Test last" })

pick("<leader>fs", "smart", "Smart find")
pick("<leader>ff", "files", "Files")
pick("<leader>fg", "grep", "Grep")
pick("<leader>fn", "grep_buffers", "Grep open buffers")
pick("<leader>fl", "lines", "Lines")
pick("<leader>fb", "buffers", "Buffers")
pick("<leader>fh", "help", "Help")
pick("<leader>fr", "resume", "Resume")
pick("<leader>fc", "files", "Config files", { cwd = vim.fn.stdpath("config") })
pick("<leader>fG", "git_files", "Git files")
pick("<leader>fp", "projects", "Projects")
pick("<leader>fo", "recent", "Recent")

map("n", "<leader>e", function()
	Snacks.explorer()
end, { desc = "Explorer" })

pick("<leader>:", "command_history", "Command history")
pick('<leader>s"', "registers", "Registers")
pick("<leader>s/", "search_history", "Search history")
pick("<leader>sa", "autocmds", "Autocmds")
pick("<leader>sb", "lines", "Buffer lines")
pick("<leader>sB", "grep_buffers", "Grep open buffers")
pick("<leader>sc", "command_history", "Command history")
pick("<leader>sC", "commands", "Commands")
pick("<leader>sd", "diagnostics", "Diagnostics")
pick("<leader>sD", "diagnostics_buffer", "Buffer diagnostics")
pick("<leader>sg", "grep", "Grep")
pick("<leader>sw", "grep_word", "Visual selection or word", nil, { "n", "x" })
pick("<leader>sh", "help", "Help pages")
pick("<leader>sH", "highlights", "Highlights")
pick("<leader>si", "icons", "Icons")
pick("<leader>sj", "jumps", "Jumps")
pick("<leader>sk", "keymaps", "Keymaps")
pick("<leader>sl", "loclist", "Location list")
pick("<leader>sm", "marks", "Marks")
pick("<leader>sM", "man", "Man pages")
pick("<leader>sq", "qflist", "Quickfix list")
pick("<leader>sR", "resume", "Resume")
pick("<leader>su", "undo", "Undo history")
pick("<leader>n", "notifications", "Notification history")

map("n", "gd", vim.lsp.buf.definition, { desc = "Goto definition" })
pick("gD", "lsp_declarations", "Goto declaration")
pick("gI", "lsp_implementations", "Goto implementation")
pick("gy", "lsp_type_definitions", "Goto t[y]pe definition")
pick("gai", "lsp_incoming_calls", "C[a]lls incoming")
pick("gao", "lsp_outgoing_calls", "C[a]lls outgoing")
pick("<leader>ss", "lsp_symbols", "LSP symbols")
pick("<leader>sS", "lsp_workspace_symbols", "LSP workspace symbols")

map("n", "gr", function()
	Snacks.picker.lsp_references()
end, { nowait = true, desc = "References" })

map({ "n", "t" }, "]]", function()
	Snacks.words.jump(vim.v.count1)
end, { desc = "Next reference" })

map({ "n", "t" }, "[[", function()
	Snacks.words.jump(-vim.v.count1)
end, { desc = "Prev reference" })

map("n", "<leader>gg", function()
	Snacks.lazygit()
end, { desc = "Lazygit" })

map({ "n", "v" }, "<leader>gb", function()
	Snacks.gitbrowse()
end, { desc = "Git browse" })

pick("<leader>gB", "git_branches", "Git branches")
pick("<leader>gl", "git_log", "Git log")
pick("<leader>gL", "git_log_line", "Git log line")
pick("<leader>gf", "git_log_file", "Git log file")
pick("<leader>gs", "git_status", "Git status")
pick("<leader>gS", "git_stash", "Git stash")
pick("<leader>gd", "git_diff", "Git diff (hunks)")

pick("<leader>gi", "gh_issue", "GitHub issues (open)")
pick("<leader>gI", "gh_issue", "GitHub issues (all)", { state = "all" })
pick("<leader>gp", "gh_pr", "GitHub PRs (open)")
pick("<leader>gP", "gh_pr", "GitHub PRs (all)", { state = "all" })

local function close(force)
	return function()
		if #vim.api.nvim_tabpage_list_wins(0) > 1 then
			vim.cmd(force and "close!" or "close")
		else
			Snacks.bufdelete({ force = force })
		end
	end
end

map({ "n", "v", "x" }, "<C-q>", close(false), { desc = "Delete buffer" })
map({ "n", "v", "x" }, "Q", close(true), { desc = "Delete buffer!" })

map("n", "<leader>un", Snacks.notifier.hide, { desc = "Dismiss notifs" })
map("n", "<leader>T", Snacks.terminal.open, { desc = "Terminal" })
map("n", "<leader>S", Snacks.scratch.open, { desc = "Scratch" })
map("n", "<leader>Ss", Snacks.scratch.select, { desc = "Select scratch buffer" })
map("n", "<leader>z", Snacks.zen.zen, { desc = "Zen mode" })
map("n", "<leader>Z", Snacks.zen.zoom, { desc = "Zoom" })
map("n", "<leader>cR", Snacks.rename.rename_file, { desc = "Rename file" })

Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle.zen():map("<leader>uz")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.dim():map("<leader>uD")

pick("<leader>uC", "colorschemes", "Colorschemes")
