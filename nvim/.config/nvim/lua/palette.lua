-- Paleta activa: la escribe `theme-apply` en ~/.local/state/theme/theme.json
-- (fuente única en ~/.config/theme/themes). Si falta, se usa Kanagawa Dragon.
local default = {
	colorscheme = "kanagawa-dragon",
	bg = "#181616",
	bg_alt = "#12120f",
	fg = "#c5c9c5",
	gray = "#393836",
	dim = "#727169",
	blue = "#7fb4ca",
	cyan = "#7aa89f",
	green = "#87a987",
	violet = "#938aa9",
	red = "#e46876",
	yellow = "#e6c384",
}

local M = {}
M.path = vim.fn.expand("~/.local/state/theme/theme.json")

--- Lee el tema del disco y actualiza los campos de M (misma tabla, sin recrearla).
function M.load()
	local p = vim.deepcopy(default)
	local f = io.open(M.path, "r")
	if f then
		local ok, data = pcall(vim.json.decode, f:read("*a"))
		f:close()
		if ok and type(data) == "table" and data.colors then
			local c = data.colors
			p.colorscheme = data.nvimColorscheme or p.colorscheme
			p.bg, p.bg_alt, p.fg = c.bg, c.bgAlt, c.fg
			p.gray, p.dim = c.surface, c.dim
			p.blue, p.cyan, p.green = c.accent, c.cyan, c.success
			p.violet, p.red, p.yellow = c.accent2, c.error, c.warning
		end
	end
	for k, v in pairs(p) do
		M[k] = v
	end
end

M.load()
return M
