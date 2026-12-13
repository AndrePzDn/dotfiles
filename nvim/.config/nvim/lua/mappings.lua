local map = vim.keymap.set
local opts = { silent = true }

vim.g.mapleader = " "

-- Helper: atajo en normal, insertar y visual (sale a normal y ejecuta el comando)
local function all_modes(lhs, cmd)
	map("n", lhs, cmd, opts)
	map({ "i", "v" }, lhs, "<Esc>" .. cmd, opts)
end

-- Block Arrow Keys

map("n", "<Up>", "<Nop>", opts)
map("n", "<Down>", "<Nop>", opts)
map("n", "<Left>", "<Nop>", opts)
map("n", "<Right>", "<Nop>", opts)

map("i", "<C-c>", "<Esc>", opts)

-- Lazy

map("n", "<leader>l", ":Lazy<CR>", opts)

-- Shortcuts as Visual Studio Code

all_modes("<C-s>", ":lua SaveFile()<CR>")
all_modes("<C-z>", "u")

-- Telescope mappings

all_modes("<C-t>", ":Telescope find_files<CR>")
all_modes("<C-f>", ":Telescope live_grep<CR>")
all_modes("<C-b>", ":Telescope file_browser<CR><Esc>")
all_modes("<C-M-b>", ":Oil --float --preview<CR>")

map("n", "<leader>fr", ":Telescope oldfiles<CR>", opts)
map("n", "<leader>bb", ":Telescope buffers<CR>", opts)

-- Buffers

map("n", "<leader>bd", function()
	require("mini.bufremove").delete(0, false)
end, opts)

-- Auto comment shortcut (<C-_> es lo que envían muchas terminales para <C-/>)

for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
	map("n", lhs, "<Plug>(comment_toggle_linewise_current)", opts)
	map("x", lhs, "<Plug>(comment_toggle_linewise_visual)", opts)
	map("i", lhs, "<Esc><Plug>(comment_toggle_linewise_current)", opts)
end

-- Competitive Programming Shortcuts

-- map("n", "<C-M-l>", ":CompetiTest run<CR>", {})
-- map("n", "<C-M-k>", ":CompetiTest add_testcase<CR>", {})

-- Git Shortcuts

map("n", "<leader>gg", ":Telescope git_status<CR><Esc>", opts)

-- LSP Shortcuts

map("n", "<leader>r", ":LspRestart<CR>", opts)

-- Formatting Shortcuts

map("n", "<M-S-f>", function()
	require("conform").format({ lsp_format = "fallback" })
end, opts)

-- Navegación entre ventanas y tmux: ver plugins/init.lua (vim-tmux-navigator)

---- Functions -----

function SaveFile()
	if vim.fn.empty(vim.fn.expand("%:t")) == 1 then
		vim.notify("No file to save", vim.log.levels.WARN)
		return
	end

	local filename = vim.fn.expand("%:t")
	local success, err = pcall(function()
		vim.cmd("silent! write")
	end)

	if success then
		vim.notify(filename .. " Saved!")
	else
		vim.notify("Error: " .. err, vim.log.levels.ERROR)
	end
end
