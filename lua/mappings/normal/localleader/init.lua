return {
  { "<leader>m", group = "Local leader" },
  {
    "<leader>m<CR>",
    function()
      vim.cmd("nohlsearch")
    end,
    desc = "Turn off highlight",
  },

  {
    "<leader>mf",
    function()
      MiniFiles.open()
    end,
    desc = "Open mini.files",
  },

  { "<leader>ml", group = "LaTeX" },
  { "<leader>mlC", desc = "Clean full" },
  { "<leader>mlG", desc = "Status all" },
  { "<leader>mlI", desc = "Full Info" },
  { "<leader>mlK", desc = "Stop all" },
  { "<leader>mlL", desc = "Compile selected" },
  { "<leader>mlT", desc = "Toggle TOC" },
  { "<leader>mlX", desc = "Reload state" },
  { "<leader>mla", desc = "Context menu" },
  { "<leader>mlc", desc = "Clean" },
  { "<leader>mle", desc = "Errors" },
  { "<leader>mlg", desc = "Status" },
  { "<leader>mli", desc = "Info" },
  { "<leader>mlk", desc = "Stop" },
  { "<leader>mll", desc = "Compile" },
  { "<leader>mlm", desc = "imaps list" },
  { "<leader>mlo", desc = "Compile output" },
  { "<leader>mlq", desc = "Log" },
  { "<leader>mls", desc = "Toggle main" },
  { "<leader>mlt", desc = "Open TOC" },
  { "<leader>mlv", desc = "View" },
  { "<leader>mlx", desc = "Reload" },

  { "<leader>mo", require("oil").open },

  { "<leader>mp", group = "LSP Pickers" },
  { "<leader>mpt", desc = "LSP Type Definition" },
}
