return {
  {
    "folke/todo-comments.nvim",
    config = true,
    event = "VeryLazy",
  },
  {
    "folke/trouble.nvim",
    opts = {
      mode = "document_diagnostics",
    },
    event = "VeryLazy",
  },
  {
    "folke/which-key.nvim",
    opts = {
      plugins = {
        spelling = {
          enabled = true,
          suggestions = 20,
        },
      },
      win = {
        no_overlap = false,
      },
    },
    config = function(_, opts)
      -- Runs which-key's setup with its window placed in the minibuffer
      require("minibuffer.integrations.which-key")(opts)
    end,
    event = "VeryLazy",
  },
  {
    "folke/ts-comments.nvim",
    config = true,
    event = "VeryLazy",
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    config = true,
  },
}
