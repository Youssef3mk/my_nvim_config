local M = {}

-- عرّف هنا أي عدد من الأوضاع عبر إضافات مختلفة
M.modes = {
	{
		name = "OneDark Dark",
		plugin = "onedark.nvim",
		colorscheme = "onedark",
		background = "dark",
		setup = function()
			require("onedark").setup({ style = "dark" })
		end,
	},
	{
		name = "Cyberdream Default",
		plugin = "cyberdream.nvim",
		colorscheme = "cyberdream",
		background = "dark",
		setup = function()
			require("cyberdream").setup({
				variant = "default",
				terminal_colors = true,
			})
		end,
	},
	{
		name = "Cyberdream Light",
		plugin = "cyberdream.nvim",
		colorscheme = "cyberdream",
		background = "light",
		setup = function()
			require("cyberdream").setup({
				variant = "light",
				terminal_colors = true,
			})
		end,
	},
	{
		name = "Cyberdream Muted",
		plugin = "cyberdream.nvim",
		colorscheme = "cyberdream",
		background = "dark",
		setup = function()
			require("cyberdream").setup({
				variant = "muted",
				terminal_colors = true,
			})
		end,
	},
}

M.current_index = 1

local function ensure_plugin_loaded(plugin_name)
	local ok, lazy = pcall(require, "lazy")
	if ok and plugin_name then
		pcall(lazy.load, { plugins = { plugin_name } })
	end
end

function M.apply(index)
	local count = #M.modes
	if count == 0 then
		return
	end

	M.current_index = ((index - 1) % count) + 1
	local mode = M.modes[M.current_index]

	ensure_plugin_loaded(mode.plugin)

	if mode.background then
		vim.o.background = mode.background
	end

	if type(mode.setup) == "function" then
		pcall(mode.setup)
	end

	local ok, err = pcall(vim.cmd.colorscheme, mode.colorscheme)
	if not ok then
		vim.notify("Failed to load colorscheme '" .. mode.colorscheme .. "': " .. tostring(err), vim.log.levels.ERROR)
		return
	end

	vim.notify("Theme: " .. mode.name, vim.log.levels.INFO)
end

function M.next()
	M.apply(M.current_index + 1)
end

function M.pick()
	local labels = {}
	for i, mode in ipairs(M.modes) do
		local marker = (i == M.current_index) and " [active]" or ""
		labels[i] = string.format("%d. %s (%s)%s", i, mode.name, mode.colorscheme, marker)
	end

	vim.ui.select(labels, { prompt = "Select Theme Mode:" }, function(_, idx)
		if idx then
			M.apply(idx)
		end
	end)
end

function M.setup(opts)
	opts = opts or {}
	if opts.modes and #opts.modes > 0 then
		M.modes = opts.modes
	end

	vim.api.nvim_create_user_command("ThemeNext", function()
		M.next()
	end, { desc = "Cycle to next theme mode" })

	vim.api.nvim_create_user_command("ThemeSelect", function()
		M.pick()
	end, { desc = "Pick a theme mode" })

	vim.keymap.set("n", "<leader>tt", M.next, { desc = "Cycle theme across plugins/modes" })
	vim.keymap.set("n", "<leader>tT", M.pick, { desc = "Select theme mode" })

	local start_idx = opts.initial_index or 1
	M.apply(start_idx)
end

return M
