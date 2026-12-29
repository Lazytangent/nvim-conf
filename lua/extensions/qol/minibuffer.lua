return {
  'simifalaye/minibuffer.nvim',
  init = function()
    vim.g.minibuffer = {
      cmd = {
        -- Incompatible with mini.cmdline, and nvim-cmp already completes the cmdline
        enabled = false,
        -- Not covered by `enabled`: calls wildtrigger() on every keystroke, which
        -- inserts matches into the cmdline unless 'wildmode' has "noselect"
        autotrigger = false,
      },
    }

    local minibuffer = require("minibuffer")

    vim.ui.select = require("minibuffer.builtin.ui_select")
    vim.ui.input = require("minibuffer.builtin.ui_input")

    vim.keymap.set("n", "<leader>;", function()
      require("minibuffer.builtin.history")({ type = "cmd" })
    end, { desc = "Find command history" })
    vim.keymap.set("n", "<leader>.", function()
      minibuffer.resume(true)
    end)
  end,
  dependencies = {
    -- force minibuffer.nvim to load after mini.nvim
    'nvim-mini/mini.nvim',
  },
}
