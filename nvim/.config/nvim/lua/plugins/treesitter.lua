return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup({
      install_dir = vim.fn.stdpath("data") .. "/site",
    })

    -- Install parsers
    require("nvim-treesitter").install({
      "lua",
      "vim",
      "vimdoc",
      "bash",
      "json",
      "yaml",
      "markdown",
      "markdown_inline",
      "html",
      "css",
      "javascript",
      "typescript",
      "tsx",
      "c",
      "cpp",
      "rust",
      "go",
      "python",
    })

    -- Enable highlighting for all buffers
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        if vim.b[args.buf].bigfile then
          return
        end
        pcall(vim.treesitter.start)
      end,
    })

    -- Enable treesitter indentation
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        if vim.b[args.buf].bigfile then
          return
        end
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })
  end,
}
