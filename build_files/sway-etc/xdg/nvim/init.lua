local vim = vim
local k = vim.keymap.set
local o = vim.opt

o.linebreak = true     -- wrap whole words
o.ignorecase = true    -- search case insensitive
o.smartcase = true     -- search matters if capital letter
o.inccommand = "split" -- for incsearch while sub
o.number = true        -- line numbers
o.laststatus = 0       -- no statusbar
o.tabstop = 4          -- display tab as 4 spaces
o.shiftwidth = 4
vim.g.wrap = true      -- wrap lines

k("i", "jj", "<esc>")
k("n", "bn", ":bnext<CR>")
k("n", "bN", ":bprevious<CR>")
k("n", "bx", ":bdelete<CR>")
k("n", "gt", ":bnext<CR>")
k("n", "gT", ":bprevious<CR>")
k("n", "<Esc>", "<cmd>nohlsearch<CR>")
k("n", "bD", ":set background=dark<cr>")
k("n", "bL", ":set background=light<cr>")
-- don't skip wrapped lines when moving up and down
k("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
k("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- remember last place in file
vim.api.nvim_create_autocmd("BufReadPost", {
	pattern = { "*" },
	callback = function()
		local mark = vim.api.nvim_buf_get_mark(0, '"')
		local lcount = vim.api.nvim_buf_line_count(0)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- highlight and delete extra whitespace
vim.cmd [[ match ExtraWhitespace /\s\+$/ ]]
vim.cmd [[ highlight ExtraWhiteSpace ctermbg=gray guibg=gray ]]
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	pattern = { "*" },
	callback = function()
		local save_cursor = vim.fn.getpos(".")
		pcall(function() vim.cmd [[%s/\s\+$//e]] end)
		vim.fn.setpos(".", save_cursor)
	end,
})

-- diagnostic text only one current line
vim.diagnostic.config({ virtual_text = { current_line = true } })
vim.cmd("set completeopt+=noselect")
-- show a float with diagnostic text
k("n", "vt", ":lua vim.diagnostic.open_float()<CR>")
k("n", "vT", function()
	local cfg = vim.diagnostic.config()
	vim.diagnostic.config({ virtual_lines = not cfg.virtual_lines })
end)

-- format on save with lsps
vim.api.nvim_create_autocmd("BufWritePre",
	{ buffer = 0, callback = function() if #vim.lsp.get_clients({ bufnr = 0 }) > 0 then vim.lsp.buf.format({ async = false }) end end })
-- lsp configs
-- all of these are installed as system packages
-- much of this was pulled from https://gpanders.com/blog/whats-new-in-neovim-0-11/
vim.lsp.config = {
	lua_ls = {
		cmd = { 'lua-language-server' },
		filetypes = { 'lua' },
	},
	gopls = {
		cmd = { 'gopls' },
		filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
	},
	pylsp = {
		cmd = { 'pylsp' },
		filetypes = { 'python' },
	},
	rust_analyzer = {
		cmd = { 'rust-analyzer' },
		filetypes = { 'rust' },
	},
	zls = {
		cmd = { 'zls' },
		filetypes = { 'zig' },
		root_markers = { 'build.zig' },
	},
}
vim.lsp.enable({ 'lua_ls', 'gopls', 'pylsp', 'rust_analyzer' })
vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client:supports_method('textDocument/completion') then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end
	end,
})

-- native 0.12 plugins
vim.pack.add({
	'https://github.com/junegunn/goyo.vim',
	'https://github.com/nvim-mini/mini.nvim',
})
vim.api.nvim_create_user_command("PackUpdate", function()
	require("vim.pack").update()
end, { desc = "Update all plugins using vim.pack" })
vim.api.nvim_create_user_command("PackClean", function()
	--require("vim.pack").clean()
	local active_plugins = {}
	local unused_plugins = {}

	for _, plugin in ipairs(vim.pack.get()) do
		active_plugins[plugin.spec.name] = plugin.active
	end

	for _, plugin in ipairs(vim.pack.get()) do
		if not active_plugins[plugin.spec.name] then
			table.insert(unused_plugins, plugin.spec.name)
		end
	end

	if #unused_plugins == 0 then
		print("No unused plugins.")
		return
	end

	local choice = vim.fn.confirm("Remove unused plugins?", "&Yes\n&No", 2)
	if choice == 1 then
		vim.pack.del(unused_plugins)
	end
end, { desc = "Clean up plugins" })

require('mini.tabline').setup()
-- seasonal colorschemes again
local season = ({ "winter", "spring", "summer", "autumn" })[math.floor(os.date("%m") % 12 / 3) + 1]
vim.cmd("silent! colorscheme mini" .. season)
