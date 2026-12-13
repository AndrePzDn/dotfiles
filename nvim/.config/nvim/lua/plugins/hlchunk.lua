local palette = require("palette")

return {
	"shellRaining/hlchunk.nvim",
	lazy = true,
	event = "VeryLazy",
	config = function()
		-- No renderiza en buffers marcados como archivo grande (ver lua/bigfile.lua)
		local BaseMod = require("hlchunk.mods.base_mod")
		local should_render = BaseMod.shouldRender
		BaseMod.shouldRender = function(self, bufnr)
			if vim.b[bufnr].bigfile then
				return false
			end
			return should_render(self, bufnr)
		end

		require("hlchunk").setup({
			chunk = {
				enable = true,
				notify = true,
				use_treesitter = true,
				chars = {
					right_arrow = "▸",
				},
				style = {
					{ fg = palette.dim },
					{ fg = palette.red },
				},
				error_sign = true,
			},
			indent = {
				use_treesitter = true,
				enable = true,
				exclude_filetypes = { "oil" }, -- oil still excluded
				-- automatically disable for filetypes without a valid Treesitter parser
				should_render = function(bufnr)
					local ft = vim.bo[bufnr].filetype
					local ok, _ = pcall(vim.treesitter.get_parser, bufnr, ft)
					return ok
				end,
			},
			line_num = {
				enable = true,
				style = {
					{ fg = palette.dim },
				},
			},
			blank = {
				enable = true,
				chars = { "." },
				style = {
					{ fg = palette.gray },
				},
			},
		})
	end,
}
