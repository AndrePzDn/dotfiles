local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
	"stevearc/conform.nvim",
	lazy = true,
	event = "BufWritePre",
	config = function()
		require("conform").setup({
			formatters_by_ft = {
				markdown = prettier,
				html = prettier,
				css = prettier,
				scss = prettier,
				json = prettier,
				jsonc = prettier,
				yaml = prettier,
				javascript = prettier,
				javascriptreact = prettier,
				typescript = prettier,
				typescriptreact = prettier,
				cs = { "csharpier" },
				go = { "gofmt" },
				python = { "autoflake" },
				lua = { "stylua" },
				luau = { "stylua" },
			},
			-- Si no hay formatter para el filetype, usa el del LSP (clangd, gopls, ...)
			format_on_save = function(bufnr)
				if vim.b[bufnr].bigfile then
					return
				end
				return { timeout_ms = 1000, lsp_format = "fallback" }
			end,
		})
	end,
}
