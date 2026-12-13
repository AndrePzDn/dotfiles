return {
	"mhinz/vim-startify",
	lazy = true,
	event = "VimEnter",
	config = function()
		vim.g.startify_lists = {
			{ type = "bookmarks", header = { "   Shortcuts" } },
			{ type = "sessions", header = { "   Sessions" } },
			{ type = "commands", header = { "   Commands" } },
		}

		-- Ícono por tipo de archivo con nvim-web-devicons
		vim.cmd([[
			function! StartifyIcon(path) abort
				return luaeval('require("nvim-web-devicons").get_icon(vim.fn.fnamemodify(_A, ":t"), nil, { default = true })', a:path)
			endfunction
		]])
		vim.g.startify_entry_format = 'StartifyIcon(absolute_path) . " " . entry_path'

		vim.g.startify_bookmarks = {
			"~/.config/nvim/init.lua",
			"~/.config/hypr/hyprland.lua",
			"~/.config/kitty/kitty.conf",
			"~/.config/waybar/config",
			"~/.zshrc",
		}

		-- El tema borra los highlights al cargar: se reaplica el color del encabezado
		local function header_hl()
			vim.api.nvim_set_hl(0, "StartifyHeader", { fg = require("palette").violet })
		end
		header_hl()
		vim.api.nvim_create_autocmd("ColorScheme", { callback = header_hl })

		vim.api.nvim_create_autocmd("User", {
			pattern = "Startified",
			callback = function()
				vim.keymap.set("n", "o", "<Plug>(startify-open-buffers)", { buffer = true })
			end,
		})

		vim.g.startify_custom_header = vim.fn["startify#center"]({
			"",
			"",
			"",
			" █████╗ ███╗   ██╗██████╗ ██████╗ ███████╗██████╗ ███████╗██████╗ ███╗   ██╗",
			"██╔══██╗████╗  ██║██╔══██╗██╔══██╗██╔════╝██╔══██╗╚══███╔╝██╔══██╗████╗  ██║",
			"███████║██╔██╗ ██║██║  ██║██████╔╝█████╗  ██████╔╝  ███╔╝ ██║  ██║██╔██╗ ██║",
			"██╔══██║██║╚██╗██║██║  ██║██╔══██╗██╔══╝  ██╔═══╝  ███╔╝  ██║  ██║██║╚██╗██║",
			"██║  ██║██║ ╚████║██████╔╝██║  ██║███████╗██║     ███████╗██████╔╝██║ ╚████║",
			"╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝ ╚═╝  ╚═╝╚══════╝╚═╝     ╚══════╝╚═════╝ ╚═╝  ╚═══╝",
			"",
			"",
			"",
		})
	end,
}
