-- Se reconstruye con la paleta activa (también al cambiar de tema en vivo)
local function build_theme()
	local palette = require("palette")
	local colors = {
		blue = palette.blue,
		cyan = palette.cyan,
		black = palette.bg_alt,
		white = palette.fg,
		red = palette.red,
		violet = palette.violet,
		gray = palette.gray,
		green = palette.green,
	}

	return {
		normal = {
			a = { fg = colors.green, bg = colors.gray, gui = "bold" },
			b = { fg = colors.white, bg = colors.gray },
			c = { fg = colors.white },
			z = { fg = colors.white, bg = colors.gray },
		},

		insert = { a = { fg = colors.blue, bg = colors.gray, gui = "bold" } },
		visual = { a = { fg = colors.violet, bg = colors.gray, gui = "bold" } },
		replace = { a = { fg = colors.red, bg = colors.gray, gui = "bold" } },

		inactive = {
			a = { fg = colors.white, bg = colors.black },
			b = { fg = colors.white, bg = colors.black },
			c = { fg = colors.white },
		},
	}
end

return {
	"nvim-lualine/lualine.nvim",
	enabled = true,
	lazy = true,
	event = "VeryLazy",
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	config = function()
		local function setup()
			require("lualine").setup({
			options = {
				theme = build_theme(),
				icons_enabled = true,
				component_separators = "|",
			},
			sections = {
				lualine_a = { { "mode", separator = { right = "|" } } },
				lualine_b = { "filename", "branch", "diff", "diagnostics" },
				lualine_c = {},
				lualine_x = {},
				lualine_y = { "filetype", "fileformat" },
				lualine_z = { { "location", separator = { left = "|" } } },
			},
			inactive_sections = {
				lualine_a = { "filename", "diagnostics" },
				lualine_c = {},
				lualine_x = { "filetype" },
				lualine_z = { "location" },
			},
			tabline = {},
			extensions = {},
			})
		end
		setup()
		vim.api.nvim_create_autocmd("ColorScheme", {
			group = vim.api.nvim_create_augroup("LualineTheme", { clear = true }),
			callback = setup,
		})
	end,
}
