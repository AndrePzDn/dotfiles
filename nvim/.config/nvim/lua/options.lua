local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.showcmd = true
opt.showmatch = true
opt.hidden = true
opt.termguicolors = true
opt.cursorline = true
opt.clipboard = "unnamedplus"
opt.colorcolumn = "80"

-- Búsqueda
opt.ignorecase = true
opt.smartcase = true

-- Ventanas y scroll
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 8
opt.signcolumn = "yes"

-- Historial y rendimiento
opt.undofile = true
opt.swapfile = false
opt.updatetime = 250
opt.timeoutlen = 400
opt.mouse = "a"
opt.completeopt = "menu,menuone,noselect"

-- Binarios de Mason disponibles desde el inicio (LSP, linters, formatters)
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not vim.env.PATH:find(mason_bin, 1, true) then
	vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

vim.diagnostic.config({
	virtual_text = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "🞫",
			[vim.diagnostic.severity.WARN] = "W",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = "💡",
		},
	},
})
