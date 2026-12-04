local roslyn_lsp_config = {
	cmd = {
		vim.fn.expand("~/.dotnet/tools/roslyn-language-server"),
		"--stdio",
	},
	settings = {
		["csharp|background_analysis"] = {
			dotnet_analyzer_diagnostics_scope = "openFiles",
			dotnet_compiler_diagnostics_scope = "openFiles",
		},
		["csharp|completion"] = {
			dotnet_show_completion_items_from_unimported_namespaces = true,
			dotnet_show_name_completion_suggestions = true,
		},
		["csharp|formatting"] = {
			dotnet_organize_imports_on_format = true,
		},
		["csharp|inlay_hints"] = {
			csharp_enable_inlay_hints_for_implicit_object_creation = true,
			csharp_enable_inlay_hints_for_implicit_variable_yes = true,
			csharp_enable_inlay_hints_for_lambda_parameter_types = true,
			csharp_enable_inlay_hints_for_types = true,
			dotnet_enable_inlay_hints_for_parameters = true,
			dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
			dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
		},
		["csharp|code_lens"] = {
			dotnet_enable_references_code_lens = true,
			dotnet_enable_tests_code_lens = true,
		},
	},
}
local group = vim.api.nvim_create_augroup("autosave", { clear = true })

vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveEnable",
	group = group,
	callback = function()
		vim.notify("AutoSave enabled", vim.log.levels.INFO)
	end,
})

vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveDisable",
	group = group,
	callback = function()
		vim.notify("AutoSave disabled", vim.log.levels.INFO)
	end,
})
return {
	{
		"jake-stewart/multicursor.nvim",
		branch = "1.0",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			local mc = require("multicursor-nvim")
			mc.setup()

			vim.keymap.set({ "n", "x" }, "<A-S-Down>", function()
				mc.lineAddCursor(1)
			end, { desc = "Add cursor below" })

			vim.keymap.set({ "n", "x" }, "<A-S-Up>", function()
				mc.lineAddCursor(-1)
			end, { desc = "Add cursor above" })

			-- إضافة مؤشر بنقرة ماوس مع Alt
			vim.keymap.set("n", "<A-LeftMouse>", mc.handleMouse, { desc = "Add/toggle cursor with Alt+Click" })
			vim.keymap.set("n", "<A-LeftDrag>", mc.handleMouseDrag)
			vim.keymap.set("n", "<A-LeftRelease>", mc.handleMouseRelease)

			vim.keymap.set({ "n", "x" }, "<C-n>", function()
				mc.matchAddCursor(1)
			end, { desc = "Add cursor at next match" })
			mc.addKeymapLayer(function(layerSet)
				layerSet({ "n", "x" }, "<Left>", mc.prevCursor)
				layerSet({ "n", "x" }, "<Right>", mc.nextCursor)
				layerSet({ "n", "x" }, "<leader>x", mc.deleteCursor)

				layerSet("n", "<Esc>", function()
					if not mc.cursorsEnabled() then
						mc.enableCursors()
					else
						mc.clearCursors()
					end
				end)
			end)
		end,
	},
	{
		"folke/trouble.nvim",
		opts = {}, -- for default options, refer to the configu ration section for custom setup.
		cmd = "Trouble",
		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<cr>",
				desc = "Diagnostics (Trouble)",
			},
			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
				desc = "Buffer Diagnostics (Trouble)",
			},
			{
				"<leader>cs",
				"<cmd>Trouble symbols toggle focus=false<cr>",
				desc = "Symbols (Trouble)",
			},
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP Definitions / references / ... (Trouble)",
			},
			{
				"<leader>xL",
				"<cmd>Trouble loclist toggle<cr>",
				desc = "Location List (Trouble)",
			},
			{
				"<leader>xQ",
				"<cmd>Trouble qflist toggle<cr>",
				desc = "Quickfix List (Trouble)",
			},
		},
	},
	{
		"Rimkomatic/switchscheme.nvim",
		lazy = false,
		cmd = { "SwitchColorscheme" },
		keys = {
			{
				"<leader>tt",
				"<cmd>SwitchColorscheme<CR>",
				desc = "ListColorschemes",
			},
		},
		config = function()
			require("switchscheme").setup({
				preview = true, -- Enable live preview
				layout = { width = 0.4, height = 0.4 }, -- Floating window size
				persist = true,
			})
		end,
	},
	-- Restore the persisted colorscheme before UI plugins initialize.
	-- Using Lazy
	{
		"navarasu/onedark.nvim",
		priority = 1000, -- make sure to load this before all the other start plugins
		lazy = false,
		config = function()
			require("onedark").setup({
				style = "darker",
			})
			require("onedark").load()
		end,
	},
	-- Folding and LSP
	{
		"kevinhwang91/nvim-ufo",
		dependencies = { "kevinhwang91/promise-async" },
		event = "BufReadPost",
		keys = {
			{
				"zR",
				function()
					require("ufo").openAllFolds()
				end,
				desc = "Open all folds",
			},
			{
				"zM",
				function()
					require("ufo").closeAllFolds()
				end,
				desc = "Close all folds",
			},
		},
		init = function()
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			capabilities.textDocument.foldingRange = {
				dynamicRegistration = false,
				lineFoldingOnly = true,
			}
			vim.lsp.config("*", { capabilities = capabilities })
		end,
		opts = {},
	},
	{
		"okuuva/auto-save.nvim",
		version = "*",
		cmd = "ASToggle",
		event = { "BufReadPost", "BufNewFile" },
		keys = {
			{
				"<leader>as",
				"<cmd>ASToggle<CR>",
				desc = "Toggle auto-save",
			},
		},
		opts = {
			enabled = true,
			trigger_events = {
				immediate_save = { "BufLeave", "FocusLost", "QuitPre", "VimSuspend" },
				defer_save = { "InsertLeave", "TextChanged", "TextChangedI" },
				cancel_deferred_save = { "InsertEnter" },
			},
			condition = nil,
			write_all_buffers = false,
			noautocmd = false,
			lockmarks = false,
			debounce_delay = 3000,
			debug = false,
		},
	},
	{
		"nvim-zh/colorful-winsep.nvim",
		event = { "WinLeave" },
		opts = {
			hi = {
				fg = "#EA87B5",
			},
		},
	},
	-- Tabline and statusline
	{
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "VeryLazy",
		keys = {
			{ "<S-h>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
			{ "<S-l>", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
			{ "<leader>bd", "<cmd>bdelete<CR>", desc = "Delete current buffer" },
			{ "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Toggle pin buffer" },
		},
		opts = {
			options = {
				mode = "tabs",
				diagnostics = "nvim_lsp",
				always_show_bufferline = true,
				offsets = {
					{
						filetype = "neo-tree",
						text = "File Explorer",
						highlight = "Directory",
						separator = true,
					},
				},
			},
		},
	},
	{
		"mawkler/modicator.nvim",
		dependencies = "navarasu/onedark.nvim", -- Add your colorscheme plugin here
		event = "VimEnter",
		init = function()
			-- These are required for Modicator to work
			vim.o.cursorline = true
			vim.o.number = true
			vim.o.termguicolors = true
		end,
		lazy = false,
		opts = {
			-- Warn if any required option above is missing. May emit false positives
			-- if some other plugin modifies them, which in that case you can just
			-- ignore. Feel free to remove this line after you've gotten Modicator to
			-- work properly.
			show_warnings = true,
		},
	},
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "VeryLazy",
		opts = {
			options = {
				theme = "onedark",
				globalstatus = true,
				section_separators = { left = "", right = "" },
				component_separators = { left = "", right = "" },
			},
			sections = {
				lualine_c = {
					"filename",
					{
						function()
							local m = vim.fn.mode()
							if m ~= "v" and m ~= "V" and m ~= "\22" then
								return ""
							end

							local p1 = vim.fn.getpos("v")
							local p2 = vim.fn.getpos(".")
							local l1, c1 = p1[2], p1[3]
							local l2, c2 = p2[2], p2[3]

							if l1 > l2 or (l1 == l2 and c1 > c2) then
								l1, l2 = l2, l1
								c1, c2 = c2, c1
							end

							if m == "V" then
								local lines = vim.api.nvim_buf_get_lines(0, l1 - 1, l2, false)
								local total = 0
								for i, line in ipairs(lines) do
									total = total + vim.fn.strchars(line)
									if i < #lines then
										total = total + 1
									end
								end
								return string.format("[%d chars | %d lines]", total, #lines)
							elseif m == "\22" then
								local min_c = math.min(c1, c2)
								local max_c = math.max(c1, c2)
								local rows = math.abs(l2 - l1) + 1
								local cols = max_c - min_c + 1
								return string.format("[%d chars (%dx%d)]", rows * cols, rows, cols)
							else
								local lines = vim.api.nvim_buf_get_text(0, l1 - 1, c1 - 1, l2 - 1, c2, {})
								local total = 0
								for i, line in ipairs(lines) do
									total = total + vim.fn.strchars(line)
									if i < #lines then
										total = total + 1
									end
								end
								local nlines = math.abs(l2 - l1) + 1
								return string.format("[%d chars | %d lines]", total, nlines)
							end
						end,
						color = { fg = "#EA87B5", gui = "bold" },
					},
				},
			},
		},
	},

	-- Notifications and UI
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			"MunifTanjim/nui.nvim",
			"rcarriga/nvim-notify",
		},
		opts = {
			lsp = {
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.stylize_markdown"] = true,
				},
			},
			presets = {
				bottom_search = false,
				command_palette = true,
				long_message_to_split = true,
				lsp_doc_border = true,
			},
		},
	},

	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			indent = { char = "│" },
			scope = { enabled = true },
		},
	},

	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {},
	},
	{
		"williamboman/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUninstallAll", "MasonUpdate", "MasonLog" },
		opts = {},
	},
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>fm",
				function()
					require("conform").format({
						lsp_format = "fallback",
						timeout_ms = 1000,
					})
				end,
				desc = "Format buffer",
			},
		},
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				cpp = { "clang_format" },
				c = { "clang_format" },
				rust = { "rustfmt" },
			},
		},
	},
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local clangd_config_dir = vim.fn.expand("~/.config/clangd")
			local clangd_config_file = clangd_config_dir .. "/config.yaml"

			if vim.fn.filereadable(clangd_config_file) == 0 then
				vim.fn.mkdir(clangd_config_dir, "p")
				local lines = {
					"CompileFlags:",
					"  Add:",
					"    - -std=c++23",
					"    - -Wall",
					"    - -Wextra",
				}
				vim.fn.writefile(lines, clangd_config_file)
			end

			vim.lsp.config("clangd", {
				cmd = { "clangd", "--background-index", "--background-index-priority=low" },
			})
			vim.lsp.enable("clangd")
			vim.lsp.config("rust_analyzer", {})
			vim.lsp.enable("rust_analyzer")
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = {
							version = "LuaJIT",
						},
						diagnostics = {
							globals = { "vim" },
						},
						workspace = {
							library = vim.api.nvim_get_runtime_file("", true),
							checkThirdParty = false,
						},
						telemetry = {
							enable = false,
						},
					},
				},
			})
			vim.lsp.enable("lua_ls")
		end,
	},
	{
		"seblyng/roslyn.nvim",
		ft = { "cs" },
		init = function()
			vim.env.ROSLYN_LANGUAGE_SERVER_DAEMON_KEEPALIVE = "0"
			vim.lsp.config("roslyn", roslyn_lsp_config)
		end,
		---@module 'roslyn.config'
		---@type RoslynNvimConfig
		opts = {
			filewatching = "auto",
			broad_search = false,
			lock_target = false,
		},
		config = function(_, opts)
			require("roslyn").setup(opts)

			local roslyn_group = vim.api.nvim_create_augroup("RoslynCleanupOnExit", { clear = true })
			vim.api.nvim_create_autocmd("VimLeavePre", {
				group = roslyn_group,
				callback = function()
					for _, client in ipairs(vim.lsp.get_clients({ name = "roslyn" })) do
						client:stop()
					end
				end,
			})
		end,
	},
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
		},
		keys = {
			{
				"<F5>",
				function()
					require("dap").continue()
				end,
				desc = "Debug: Start/Continue",
			},
			{
				"<F10>",
				function()
					require("dap").step_over()
				end,
				desc = "Debug: Step Over",
			},
			{
				"<F11>",
				function()
					require("dap").step_into()
				end,
				desc = "Debug: Step Into",
			},
			{
				"<F12>",
				function()
					require("dap").step_out()
				end,
				desc = "Debug: Step Out",
			},
			{
				"<leader>db",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Debug: Toggle Breakpoint",
			},
			{
				"<leader>du",
				function()
					require("dapui").toggle()
				end,
				desc = "Debug: Toggle UI",
			},
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			dapui.setup()

			dap.listeners.after.event_initialized["dapui_config"] = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated["dapui_config"] = function()
				dapui.close()
			end
			dap.listeners.before.event_exited["dapui_config"] = function()
				dapui.close()
			end

			local function run_build_cmd(cmd, cwd)
				vim.notify("Building before debug...", vim.log.levels.INFO)
				local output = vim.fn.system(string.format("cd %s && %s", vim.fn.shellescape(cwd), cmd))
				if vim.v.shell_error ~= 0 then
					vim.notify("Build failed:\n" .. output, vim.log.levels.ERROR)
					return false
				end
				return true
			end

			dap.adapters.gdb = {
				type = "executable",
				command = "gdb",
				args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
			}

			dap.adapters.coreclr = {
				type = "executable",
				command = "netcoredbg",
				args = { "--interpreter=vscode" },
			}

			dap.configurations.cpp = {
				{
					name = "Build & Launch file (GDB)",
					type = "gdb",
					request = "launch",
					program = function()
						local dir = vim.fn.expand("%:p:h")
						local file = vim.fn.expand("%:p")
						local out = vim.fn.expand("%:p:r")
						local compiler = vim.bo.filetype == "c" and "gcc -std=c17" or "g++ -std=c++23"
						local cmd = string.format(
							"%s -O0 -g -Wall -Wextra %s -o %s",
							compiler,
							vim.fn.shellescape(file),
							vim.fn.shellescape(out)
						)

						if not run_build_cmd(cmd, dir) then
							return dap.ABORT
						end
						return out
					end,
					cwd = "${workspaceFolder}",
					stopAtBeginningOfMainSubprogram = false,
				},
			}
			dap.configurations.c = dap.configurations.cpp

			dap.configurations.rust = {
				{
					name = "Cargo Build & Launch (GDB)",
					type = "gdb",
					request = "launch",
					program = function()
						local root = vim.fs.root(0, { "Cargo.toml" }) or vim.fn.getcwd()
						if not run_build_cmd("cargo build", root) then
							return dap.ABORT
						end

						local cargo_toml = root .. "/Cargo.toml"
						local pkg_name = nil
						if vim.fn.filereadable(cargo_toml) == 1 then
							for _, line in ipairs(vim.fn.readfile(cargo_toml)) do
								local name = line:match('^%s*name%s*=%s*"([^"]+)"')
								if name then
									pkg_name = name:gsub("-", "_")
									break
								end
							end
						end

						if pkg_name then
							local candidate = root .. "/target/debug/" .. pkg_name
							if vim.fn.executable(candidate) == 1 then
								return candidate
							end
						end

						local matches = vim.fn.glob(root .. "/target/debug/*", false, true)
						for _, path in ipairs(matches) do
							if vim.fn.isdirectory(path) == 0 and vim.fn.executable(path) == 1 then
								return path
							end
						end

						return vim.fn.input("Path to Rust executable: ", root .. "/target/debug/", "file")
					end,
					cwd = function()
						return vim.fs.root(0, { "Cargo.toml" }) or "${workspaceFolder}"
					end,
					stopAtBeginningOfMainSubprogram = false,
				},
			}

			dap.configurations.cs = {
				{
					name = "Dotnet Build & Launch (netcoredbg)",
					type = "coreclr",
					request = "launch",
					program = function()
						local file_dir = vim.fn.expand("%:p:h")
						local marker = vim.fs.find(function(name, path)
							if name:match("%.sln$") or name:match("%.csproj$") then
								return true
							end
							return false
						end, { upward = true, path = file_dir, type = "file" })[1]

						local root = marker and vim.fs.dirname(marker) or vim.fn.getcwd()
						local csproj_path = marker and marker:match("%.csproj$") and marker or nil

						if not csproj_path then
							local found = vim.fn.glob(root .. "/**/*.csproj", false, true)
							if #found > 0 then
								csproj_path = found[1]
							end
						end

						if not csproj_path then
							vim.notify("No .csproj or .sln found starting from: " .. file_dir, vim.log.levels.ERROR)
							return dap.ABORT
						end

						local build_cmd = "dotnet build " .. vim.fn.shellescape(csproj_path)
						if not run_build_cmd(build_cmd, root) then
							return dap.ABORT
						end

						local proj_name = vim.fn.fnamemodify(csproj_path, ":t:r")
						local proj_dir = vim.fs.dirname(csproj_path)
						local dlls = vim.fn.glob(proj_dir .. "/bin/Debug/**/" .. proj_name .. ".dll", false, true)
						if #dlls > 0 then
							return dlls[1]
						end

						local any_dlls = vim.fn.glob(proj_dir .. "/bin/Debug/**/*.dll", false, true)
						if #any_dlls > 0 then
							return any_dlls[1]
						end

						return vim.fn.input("Path to .dll: ", proj_dir .. "/bin/Debug/", "file")
					end,
					cwd = function()
						local file_dir = vim.fn.expand("%:p:h")
						local marker = vim.fs.find(function(name)
							return name:match("%.sln$") or name:match("%.csproj$")
						end, { upward = true, path = file_dir, type = "file" })[1]
						return marker and vim.fs.dirname(marker) or vim.fn.getcwd()
					end,
				},
			}
		end,
	},
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		keys = {
			{ "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
			{ "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Search text in project" },
			{ "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Open buffers" },
			{ "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help tags" },
			{ "<leader>fr", "<cmd>Telescope oldfiles<CR>", desc = "Recent files" },
		},
		opts = {
			defaults = {
				file_ignore_patterns = { "node_modules", ".git/", "target/", "bin/", "obj/" },
			},
		},
	},

	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		keys = {
			{ "<leader>e", "<cmd>Neotree toggle<CR>", desc = "Toggle file explorer" },
			{ "<leader>o", "<cmd>Neotree focus<CR>", desc = "Focus file explorer" },
		},
		opts = {
			filesystem = {
				follow_current_file = {
					enabled = true,
				},
				hijack_netrw_behavior = "open_default",
			},
			window = {
				width = 30,
			},
		},
	},
	{
		"Crysthamus/nvim-file-operations",
		event = "VeryLazy",
		-- branch = "compat" -- if you are on Neovim <= 0.10
		dependencies = {
			"nvim-neo-tree/neo-tree.nvim", -- makes sure that this loads after Neo-tree.
		},
		config = function()
			require("nvim-file-operations").setup()
		end,
	},
	{
		"s1n7ax/nvim-window-picker",
		event = "VeryLazy",
		version = "2.*",
		config = function()
			require("window-picker").setup({
				filter_rules = {
					include_current_win = false,
					autoselect_one = true,
					-- filter using buffer options
					bo = {
						-- if the file type is one of following, the window will be ignored
						filetype = { "neo-tree", "neo-tree-popup", "notify" },
						-- if the buffer type is one of following, the window will be ignored
						buftype = { "terminal", "quickfix" },
					},
				},
			})
		end,
	},
	{
		"saghen/blink.cmp",
		version = "*",
		event = "InsertEnter",
		opts = {
			keymap = {
				preset = "default",
				["<C-y>"] = false,
				["<CR>"] = { "accept", "fallback" },
			},
			completion = {
				menu = { auto_show = true },
			},
			sources = { default = { "lsp", "path", "snippets", "buffer" } },
		},
	},

	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local parsers_by_filetype = {
				lua = "lua",
				rust = "rust",
				c = "c",
				cpp = "cpp",
				cs = "c_sharp",
			}
			local filetypes = vim.tbl_keys(parsers_by_filetype)
			local function start_highlighting(buf)
				local language = parsers_by_filetype[vim.bo[buf].filetype]
				if language then
					vim.treesitter.start(buf, language)
				end
			end

			local install = require("nvim-treesitter").install(vim.tbl_values(parsers_by_filetype))
			install:await(function(err, success)
				if err then
					vim.notify(
						"Failed to install configured Tree-sitter parsers: " .. tostring(err),
						vim.log.levels.ERROR
					)
					return
				end
				if not success then
					vim.notify("Tree-sitter did not install all configured parsers.", vim.log.levels.ERROR)
					return
				end

				vim.api.nvim_create_autocmd("FileType", {
					pattern = filetypes,
					callback = function(ev)
						start_highlighting(ev.buf)
					end,
				})
				for _, buf in ipairs(vim.api.nvim_list_bufs()) do
					if vim.api.nvim_buf_is_loaded(buf) then
						start_highlighting(buf)
					end
				end
			end)
		end,
	},
	{
		"CRAG666/code_runner.nvim",
		opts = {
			filetype = {
				cpp = "cd $dir && g++ -std=c++23 -O2 $fileName -o $fileNameWithoutExt && ./$fileNameWithoutExt",
				rust = "cd $dir && cargo run --release",
				cs = "cd $dir && dotnet run",
			},
		},
		keys = {
			{ "<C-r>", "<cmd>RunCode<CR>", silent = false, desc = "Run Code" },
			{ "<leader>rft", "<cmd>RunFile tab<CR>", silent = false, desc = "Run File in Tab" },
			{ "<C-p>", "<cmd>RunProject<CR>", silent = false, desc = "Run Project" },
			{ "<C-k>", "<cmd>RunClose<CR>", silent = false, desc = "Close Runner" },
			{ "<leader>crf", "<cmd>CRFiletype<CR>", silent = false, desc = "Configure Filetypes" },
			{ "<leader>crp", "<cmd>CRProjects<CR>", silent = false, desc = "Configure Projects" },
		},
	},
	{
		"xeluxee/competitest.nvim",
		dependencies = "MunifTanjim/nui.nvim",
		cmd = { "CompetiTest" },
		opts = {
			floating_border = "rounded",
			save_current_file = true,
			evaluate_template_modifiers = true,
			testcases_use_single_file = true,
			testcases_auto_detect_storage = true,
			testcases_directory = "./.competitest",
			received_problems_path = "$(CWD)/$(JUDGE)/$(CONTEST)/$(PROBLEM).$(FEXT)",
			received_contests_directory = "$(CWD)/$(JUDGE)/$(CONTEST)",
			received_contests_problems_path = "$(PROBLEM).$(FEXT)",
			compile_command = {
				cpp = {
					exec = "g++",
					args = {
						"-std=c++23",
						"-O2",
						"-Wall",
						"-Wextra",
						"$(FNAME)",
						"-o",
						"$(FNOEXT)",
					},
				},
			},
			template_file = {
				cpp = "~/.config/nvim/templates/cp.cpp",
			},
			run_command = {
				cpp = { exec = "./$(FNOEXT)" },
			},
			runner_ui = {
				interface = "popup",
				mappings = {
					run_again = "R",
					run_all_again = "<C-r>",
					kill_process = "K",
					kill_all_processes = "<C-k>",
					view_input = "i",
					view_expected_output = "a",
					view_stdout = "o",
					view_stderr = "e",
					toggle_diff = "d",
					close = { "q", "Q" },
				},
			},
			editor_ui = {
				normal_mode_mappings = {
					switch_window = { "<Tab>", "<C-w>w" },
					save_and_close = "<C-s>",
					cancel = "q",
				},
				insert_mode_mappings = {
					switch_window = { "<C-w>w" },
					save_and_close = "<C-s>",
				},
			},
		},
		keys = {
			{ "<leader>tr", "<cmd>CompetiTest run<CR>", desc = "CompetiTest: Run all testcases" },
			{ "<leader>cR", "<cmd>CompetiTest run_no_compile<CR>", desc = "CompetiTest: Run without compile" },
			{ "<leader>cs", "<cmd>CompetiTest show_ui<CR>", desc = "CompetiTest: Show results UI" },
			{ "<leader>at", "<cmd>CompetiTest add_testcase<CR>", desc = "CompetiTest: Add testcase" },
			{ "<leader>ut", "<cmd>CompetiTest edit_testcase<CR>", desc = "CompetiTest: Edit testcase" },
			{ "<leader>dt", "<cmd>CompetiTest delete_testcase<CR>", desc = "CompetiTest: Delete testcase" },
			{ "<leader>rp", "<cmd>CompetiTest receive problem<CR>", desc = "CompetiTest: Receive problem" },
			{ "<leader>rc", "<cmd>CompetiTest receive contest<CR>", desc = "CompetiTest: Receive contest" },
			{ "<leader>rt", "<cmd>CompetiTest receive testcases<CR>", desc = "CompetiTest: Receive testcases" },
		},
	},
}
