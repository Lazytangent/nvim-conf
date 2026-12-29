return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
    branch = 'main',
    config = function()
      vim.g.skip_ts_context_commentstring_module = true
      require 'extensions.treesitter.configs.treesitter'

      -- require 'extensions.treesitter.configs.http-parser'
    end,
  },
  {
    "MeanderingProgrammer/treesitter-modules.nvim",
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    config = true,
  },
  -- "nvim-treesitter/nvim-treesitter-refactor",
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = 'main',
    config = true,
  },

  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    opts = {
      enable_autocmd = false,
      languages = {
        javascript = {
          __default = '// %s',
          jsx_element = '{/* %s */}',
          jsx_fragment = '{/* %s */}',
          jsx_attribute = '// %s',
          comment = '// %s',
        },
      },
    },
  },

  {
    "brianhuster/treesitter-endwise.nvim",
    init = function()
      -- Only the languages it has queries for; it errors on filetypes without a
      -- treesitter language, such as minibuffer.nvim's pickers
      vim.g.treesitter_endwise_filetypes = { 'ruby', 'lua', 'vim', 'sh', 'bash', 'elixir', 'fish', 'julia' }
    end,
  },
  -- "RRethy/nvim-treesitter-endwise",

  "windwp/nvim-ts-autotag",
  {
    "David-Kunz/treesitter-unit",
  },
  {
    url = "https://gitlab.com/HiPhish/rainbow-delimiters.nvim.git",
    main = 'rainbow-delimiters.setup',
    config = true,
  },
}
