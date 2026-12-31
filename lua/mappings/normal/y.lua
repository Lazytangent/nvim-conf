return {
  {
    "yp", -- Yank absolute Path of current buffer
    function()
      -- :help expand()
      local path = vim.fn.expand("%:p")
      -- :help setreg
      vim.fn.setreg("+", path)
    end,
    desc = "Yank absolute path of current buffer",
  },

  { "yo", group = "option" },
  { "yon", "<cmd>set number!<cr>", desc = "number" },
  { "yor", "<cmd>set relativenumber!<cr>", desc = "relativenumber" },
  { "yos", "<cmd>set spell!<cr>", desc = "spell" },
  { "yow", "<cmd>set wrap!<cr>", desc = "wrap" },

  { "yom", "<cmd>set modifiable<cr>", desc = "Set modifiable" },
  {
    "yoz",
    function()
      if vim.g.syntax_on == 1 then
        vim.cmd("syntax off")
      else
        vim.cmd("syntax enable")
      end
    end,
    desc = "Toggle syntax",
  },
  {
    "yb.",
    function()
      vim.wo.winfixbuf = not vim.wo.winfixbuf
    end,
    desc = "Pin buffer to window",
  },
}
