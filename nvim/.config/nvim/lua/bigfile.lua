-- Archivos grandes: desactiva lo que más pesa (treesitter, resaltado de colores,
-- guías de indentación, git, formato al guardar, completado) solo en ese buffer.
-- Se marca con vim.b.bigfile = true; los plugins lo consultan.
local max_size = vim.g.bigfile_size or (512 * 1024) -- bytes

vim.api.nvim_create_autocmd("BufReadPre", {
	group = vim.api.nvim_create_augroup("bigfile", { clear = true }),
	callback = function(args)
		local ok, stat = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
		if not (ok and stat and stat.size > max_size) then
			return
		end
		vim.b[args.buf].bigfile = true
		vim.bo[args.buf].swapfile = false
		vim.schedule(function()
			vim.notify(
				("Archivo grande (%d KB): funciones pesadas desactivadas"):format(math.floor(stat.size / 1024)),
				vim.log.levels.INFO
			)
		end)
	end,
})

-- vim.wo también cambia el valor global; scope = "local" solo afecta a esta ventana
local function set_local(name, value)
	vim.api.nvim_set_option_value(name, value, { scope = "local", win = 0 })
end

-- Después de FileType y de que el buffer se muestre en una ventana
vim.api.nvim_create_autocmd("BufWinEnter", {
	group = "bigfile",
	callback = function(args)
		-- Las opciones de ventana persisten al cambiar de buffer: restaurarlas
		if not vim.b[args.buf].bigfile then
			if vim.w.bigfile_applied then
				vim.w.bigfile_applied = nil
				for _, opt in ipairs({ "cursorline", "relativenumber", "colorcolumn", "foldmethod", "wrap" }) do
					set_local(opt, vim.go[opt])
				end
			end
			return
		end
		vim.w.bigfile_applied = true
		set_local("cursorline", false)
		set_local("relativenumber", false)
		set_local("colorcolumn", "")
		set_local("foldmethod", "manual")
		set_local("wrap", false)
		vim.bo[args.buf].syntax = "OFF"
		vim.bo[args.buf].indentexpr = ""
		local colorizer = package.loaded["colorizer"]
		if colorizer then
			pcall(colorizer.detach_from_buffer, args.buf)
		end
	end,
})
