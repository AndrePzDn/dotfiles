return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"saghen/blink.cmp",
		"seblj/roslyn.nvim",
	},
	opts = {
		servers = {
			gopls = {},
			ts_ls = {},
			clangd = {},
			tailwindcss = {},
			html = {},
			eslint = {},
			jdtls = {},
			hyprls = {},
			-- pylsp = {},
			pyright = {},
			dockerls = {},
		},
	},

	config = function(_, opts)
		local capabilities = require("blink.cmp").get_lsp_capabilities()

		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(event)
				local bufnr = event.buf
				local keymap = vim.keymap.set
				local _opts = { buffer = bufnr, silent = true }

				keymap("n", "K", vim.lsp.buf.hover, _opts)
				keymap("n", "gd", vim.lsp.buf.definition, _opts)
				keymap("n", "gt", vim.lsp.buf.type_definition, _opts)
				keymap("n", "gi", vim.lsp.buf.implementation, _opts)
				keymap("n", "gr", vim.lsp.buf.references, _opts)
				keymap("n", "<F2>", vim.lsp.buf.rename, _opts)
				keymap("n", "<leader>uh", function()
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
				end, _opts)
				keymap("n", "<leader>f", vim.lsp.buf.code_action, _opts)

				keymap("n", "<leader>j", function()
					vim.diagnostic.jump({ count = 1, float = true })
				end, _opts)

				keymap("n", "<leader>k", function()
					vim.diagnostic.jump({ count = -1, float = true })
				end, _opts)
			end,
		})

		vim.lsp.config("lua_ls", {
			capabilities = capabilities,
			settings = {
				Lua = {
					diagnostics = {
						globals = { "vim" },
					},
					workspace = {
						library = {
							[vim.fn.expand("$VIMRUNTIME/lua")] = true,
							[vim.fn.stdpath("config") .. "/lua"] = true,
						},
					},
				},
			},
		})

		vim.lsp.config("roslyn", {
			settings = {
				["csharp|inlay_hints"] = {
					csharp_enable_inlay_hints_for_implicit_object_creation = true,
					csharp_enable_inlay_hints_for_implicit_variable_types = true,
				},
				["csharp|code_lens"] = {
					dotnet_enable_references_code_lens = true,
				},
			},
		})

		-- Solo habilita servidores cuyo binario existe (evita errores al abrir archivos)
		local function enable_if_installed(server, cmd)
			cmd = cmd or (vim.lsp.config[server] or {}).cmd
			-- jdtls define cmd como función: se comprueba su binario directamente
			if server == "jdtls" then
				cmd = { "jdtls" }
			end
			if type(cmd) == "function" or (type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1) then
				vim.lsp.enable(server)
			end
		end

		for server, config in pairs(opts.servers) do
			config.capabilities = config.capabilities or capabilities
			vim.lsp.config(server, config)
			enable_if_installed(server)
		end

		enable_if_installed("lua_ls")
		-- roslyn.nvim gestiona su propio servidor; requiere dotnet
		enable_if_installed("roslyn", { "dotnet" })
	end,
}
