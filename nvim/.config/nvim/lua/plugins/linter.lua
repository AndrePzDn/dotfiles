return {
	"mfussenegger/nvim-lint",
	lazy = true,
	event = { "BufReadPost", "BufNewFile" },
	config = function()
		local lint = require("lint")
		lint.linters_by_ft = {
			python = { "flake8" },
			lua = { "luacheck" },
			go = { "golangci-lint" },
			html = { "htmlhint" },
			css = { "stylelint" },
		}

		vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
			group = vim.api.nvim_create_augroup("lint", { clear = true }),
			callback = function(args)
				if vim.b[args.buf].bigfile then
					return
				end
				lint.try_lint()
			end,
		})
	end,
}
