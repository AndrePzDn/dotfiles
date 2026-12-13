return {
	-- Themes
	{ "morhetz/gruvbox", lazy = true },
	{ "shaunsingh/nord.nvim", lazy = true },
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = true,
	},
	{
		"rebelot/kanagawa.nvim",
		priority = 1000,
		lazy = true,
		config = function()
			require("kanagawa").setup({
				compile = false, -- enable compiling the colorscheme
				undercurl = true, -- enable undercurls
				commentStyle = { italic = true },
				functionStyle = {},
				keywordStyle = { italic = true },
				statementStyle = { bold = true },
				typeStyle = {},
				transparent = true, -- do not set background color
				dimInactive = false, -- dim inactive window `:h hl-NormalNC`
				terminalColors = true, -- define vim.g.terminal_color_{0,17}
				colors = { -- add/modify theme and palette colors
					palette = {},
					theme = {
						wave = {},
						lotus = {},
						dragon = {},
						all = {
							ui = {
								bg_gutter = "none", -- set bg color for normal background
								bg_sidebar = "none", -- set bg color for sidebar like nvim-tree
								bg_float = "none", -- set bg color for floating windows
							},
						},
					},
				},
				overrides = function(colors) -- add/modify highlights
					return {
						LineNr = { bg = "none" },
						NormalFloat = { bg = "none" },
						FloatBorder = { bg = "none" },
						FloatTitle = { bg = "none" },
						TelescopeNormal = { bg = "none" },
						TelescopeBorder = { bg = "none" },
						LspInfoBorder = { bg = "none" },
					}
				end,
				theme = "dragon",
				background = { -- map the value of 'background' option to a theme
					dark = "dragon",
					light = "lotus",
				},
			})
		end,
	},

	-- Buffer Optimization
	{ "echasnovski/mini.bufremove", version = "*" },

	-- Competitive programming
	-- { "MunifTanjim/nui.nvim" },
	-- { "xeluxee/competitest.nvim" },

	-- Git
	{
		"lewis6991/gitsigns.nvim",
		lazy = true,
		event = "BufReadPost",
		opts = {
			on_attach = function(bufnr)
				if vim.b[bufnr].bigfile then
					return false
				end
				local gs = require("gitsigns")
				local function m(lhs, rhs, desc)
					vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
				end
				m("]h", function()
					gs.nav_hunk("next")
				end, "Siguiente hunk")
				m("[h", function()
					gs.nav_hunk("prev")
				end, "Hunk anterior")
				m("<leader>hs", gs.stage_hunk, "Stage hunk")
				m("<leader>hr", gs.reset_hunk, "Reset hunk")
				m("<leader>hp", gs.preview_hunk, "Preview hunk")
				m("<leader>hb", gs.blame_line, "Blame de la línea")
			end,
		},
	},

	-- Snippets
	{ "L3MON4D3/LuaSnip", lazy = true, event = "InsertEnter" },
	{ "rafamadriz/friendly-snippets", lazy = true, event = "InsertEnter" },

	-- Navegación entre ventanas (y paneles de tmux) con Ctrl + h/j/k/l
	{
		"christoomey/vim-tmux-navigator",
		cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
		keys = {
			{ "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Ventana izquierda" },
			{ "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Ventana abajo" },
			{ "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Ventana arriba" },
			{ "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Ventana derecha" },
		},
		init = function()
			vim.g.tmux_navigator_no_mappings = 1
		end,
	},

	-- Dotnet
	-- { "Hoffs/omnisharp-extended-lsp.nvim", lazy = true, event = "VeryLazy" },

	-- DB testing
	{ "tpope/vim-dadbod", lazy = true, event = "VeryLazy" },
	{ "kristijanhusak/vim-dadbod-ui", lazy = true, event = "VeryLazy" },
	{ "kristijanhusak/vim-dadbod-completion", lazy = true, event = "VeryLazy" },

	-- Scroll suave. Sin <C-b>/<C-f> (los usa Telescope); <C-d>/<C-u> mueven 10 líneas
	{
		"karb94/neoscroll.nvim",
		config = function()
			local neoscroll = require("neoscroll")
			neoscroll.setup({ mappings = { "zt", "zz", "zb" } })
			vim.keymap.set({ "n", "v", "x" }, "<C-d>", function()
				neoscroll.scroll(10, { move_cursor = true, duration = 100 })
			end, { silent = true })
			vim.keymap.set({ "n", "v", "x" }, "<C-u>", function()
				neoscroll.scroll(-10, { move_cursor = true, duration = 100 })
			end, { silent = true })
		end,
	},
}
