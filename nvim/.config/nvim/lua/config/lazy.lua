-- Bootstrap lazy.nvim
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

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("mappings")
require("options")
require("bigfile")

-- Setup lazy.nvim
require("lazy").setup({
	spec = {
		-- importa todos los archivos de lua/plugins/
		{ import = "plugins" },
	},
	install = { colorscheme = { require("palette").colorscheme } },
	-- revisa actualizaciones de plugins sin notificar
	checker = {
		enabled = true,
		notify = false,
	},
})

-- colorscheme del tema activo; si falla (plugin ausente) cae a kanagawa-dragon
if not pcall(vim.cmd.colorscheme, require("palette").colorscheme) then
	vim.cmd.colorscheme("kanagawa-dragon")
end

-- Recarga en vivo al ejecutar `theme-apply`: vigila el JSON del tema.
local palette = require("palette")
local watcher = vim.uv.new_fs_event()
local debounce = vim.uv.new_timer()
local function watch()
	watcher:stop()
	watcher:start(palette.path, {}, function()
		debounce:stop()
		debounce:start(150, 0, vim.schedule_wrap(function()
			palette.load()
			if not pcall(vim.cmd.colorscheme, palette.colorscheme) then
				pcall(vim.cmd.colorscheme, "kanagawa-dragon")
			end
			pcall(vim.api.nvim_exec_autocmds, "ColorScheme", {})
			watch() -- theme-apply reemplaza el archivo: hay que re-armar el watcher
		end))
	end)
end
pcall(watch)
