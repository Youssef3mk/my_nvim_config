-- ============================================================================
-- 1. Bootstrap lazy.nvim
-- ============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

-- ============================================================================
-- 2. Leader Keys & Editor Options
-- ============================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.termguicolors = true
opt.number = true
opt.relativenumber = false
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false

opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"
opt.updatetime = 250
opt.splitright = true
opt.splitbelow = true
opt.undofile = true
opt.clipboard = "unnamedplus"
vim.env.TERMINAL = "ghostty"
vim.g.terminal_emulator = "ghostty"
vim.api.nvim_set_var("terminal_emulator", "ghostty")
opt.foldcolumn = "0"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true
opt.fillchars = vim.tbl_extend("force", opt.fillchars:get(), {
	fold = " ",
	foldopen = "",
	foldclose = "",
	foldsep = "│",
})
--  ============================================================================
-- 3. General Keymaps (Normal & Visual Modes)
-- ============================================================================
local map = vim.keymap.set
-- ============================================================================
-- utills
-- ============================================================================
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa!<CR>", { desc = "Quit all without saving" })

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })
-- ============================================================================
-- Insert visual normal  Mode: Move, Duplicate, Copy, Cut & Paste
-- ============================================================================
--
-- -------------------Duplicate   insert mode removed it make errors
map("x", "<C-S-Up>", ":t'<-1<CR>gv", { desc = "Duplicate selection up" })
map("n", "<C-S-Up>", "<cmd>t-1<CR>", { desc = "Duplicate line up" })
map("n", "<C-S-Down>", "<cmd>t.<CR>", { desc = "Duplicate line down" })
map("x", "<C-S-Down>", ":t'><CR>gv", { desc = "Duplicate selection down" })

---------------copy paste cut

map("i", "<C-S-c>", "<Cmd>let @+ = getline('.')<CR>", { desc = "Copy current line to clipboard in Insert mode" })
map("i", "<C-S-x>", '<Esc>"+ddi', { desc = "Cut current line to clipboard and stay in Insert mode" })
map("i", "<C-S-v>", "<C-r>+", { desc = "Paste from clipboard in Insert mode" })

map("n", "<C-S-c>", '"+yy', { desc = "Copy line to clipboard" })
map("x", "<C-S-c>", '"+y', { desc = "Copy selection to clipboard" })

map("n", "<C-S-x>", '"+dd', { desc = "Cut line to clipboard" })
map("x", "<C-S-x>", '"+d', { desc = "Cut selection to clipboard" })

map("n", "<C-S-v>", '"+p', { desc = "Paste from clipboard" })
map("x", "<C-S-v>", '"+p', { desc = "Paste over selection from clipboard" })
map("i", "<C-S-v>", "<C-r>+", { desc = "Paste from clipboard in Insert mode" })

-------------------------- move  insert mode removed make erros

map("n", "<A-Down>", "<cmd>m .+1<CR>==", { desc = "Move line down normal mode " })
map("n", "<A-Up>", "<cmd>m .-2<CR>==", { desc = "Move line up normal mode" })
map("x", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down visual mode" })
map("x", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up visual mode " })

-- ============================================================================
-- Undo & Redo (Ctrl+Z / Ctrl+Y)   insert normal visual modes
-- ============================================================================
map("n", "<C-z>", "u", { desc = "Undo" })
map("i", "<C-z>", "<C-o>u", { desc = "Undo" })
map("v", "<C-z>", "<Esc>u", { desc = "Undo" })

map("n", "<C-y>", "<C-r>", { desc = "Redo" })
map("i", "<C-y>", "<C-o><C-r>", { desc = "Redo" })
map("v", "<C-y>", "<Esc><C-r>", { desc = "Redo" })
-- Copy full file path
vim.keymap.set("n", "<leader>p", function()
	local path = vim.fn.expand("%:p")
	if path == "" then
		vim.notify("Current buffer has no file path.", vim.log.levels.WARN)
		return
	end
	vim.fn.setreg("+", path)
	vim.notify("Copied: " .. path, vim.log.levels.INFO)
end, { desc = "Copy full file path" })
-- ============================================================================
-- Open Hovered Neo-tree File (or Current Buffer File) in New Ghostty Window
-- ============================================================================
local function get_target_file_for_ghostty()
	if vim.bo.filetype == "neo-tree" then
		local ok, manager = pcall(require, "neo-tree.sources.manager")
		if ok then
			local source_name = vim.b.neo_tree_source or "filesystem"
			local state = manager.get_state(source_name)
			local node = state and state.tree and state.tree:get_node()
			if node then
				if node.type == "file" then
					return node:get_id(), 1
				elseif node.type == "directory" then
					vim.notify("Select File not Folder ", vim.log.levels.WARN)
					return nil, nil
				end
			end
		end
	end

	local file = vim.fn.expand("%:p")
	local line = vim.fn.line(".")
	return file, line
end

local function ghostty_open_selected_or_current()
	local file, line = get_target_file_for_ghostty()
	if not file or file == "" then
		vim.notify(" error in open file ", vim.log.levels.WARN)
		return
	end

	local dir = vim.fn.fnamemodify(file, ":h")
	local nvim_cmd = string.format("nvim +%d %s", line or 1, vim.fn.shellescape(file))

	vim.fn.jobstart({ "ghostty", "--working-directory=" .. dir, "-e", "sh", "-lc", nvim_cmd }, { detach = true })
end

map("n", "<leader>og", ghostty_open_selected_or_current, {
	desc = "Open selected Neo-tree file or current file in new Ghostty window",
})

-- Window Splits (Explicit Direction)
map("n", "<leader><Left>", "<cmd>leftabove vsplit<CR>", { desc = "Split window left" })
map("n", "<leader><Right>", "<cmd>rightbelow vsplit<CR>", { desc = "Split window right" })
map("n", "<leader><Up>", "<cmd>aboveleft split<CR>", { desc = "Split window above" })
map("n", "<leader><Down>", "<cmd>belowright split<CR>", { desc = "Split window below" })
map("n", "<leader>we", "<C-w>=", { desc = "Equalize split sizes" })
map("n", "<leader>wx", "<cmd>close<CR>", { desc = "Close current split" })
-------------------------------
map("n", "<Tab>", "za", { desc = "Toggle fold under cursor" })
-----------code actions
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local opts = { buffer = ev.buf }
		map("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Go to definition" }))
		map("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Hover documentation" }))
		map("n", "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "Code action" }))
		map("n", "[h", vim.diagnostic.goto_prev, vim.tbl_extend("force", opts, { desc = "Previous diagnostic" }))
		map("n", "]h", vim.diagnostic.goto_next, vim.tbl_extend("force", opts, { desc = "Next diagnostic" }))
	end,
})
-- Window Navigation (Clean Ctrl +hjkl) w w w
map("n", "<A-Lift>", "<C-w>h", { desc = "Focus right  window" })
map("n", "<A-Down>", "<C-w>j", { desc = "Focus lower window" })
map("n", "<A-Up>", "<C-w>k", { desc = "Focus upper window" })
map("n", "<A-Right>", "<C-w>l", { desc = "Focus left  window" })
-- ============================================================================
-- 4. Plugins Setup (lazy.nvim) and theme layer
-- ============================================================================
require("lazy").setup(require("plugin.basic"))
