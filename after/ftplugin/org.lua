vim.cmd([[
  iabbrev jose JOSE
  iabbrev joseh JOSE Header
]])

require('user.abbrevs').apply_abbrevs()

vim.opt_local.conceallevel = 2
vim.opt_local.spell = true
vim.opt_local.formatoptions:append('r')

vim.keymap.set('i', '<C-CR>', '<cmd>lua require("orgmode").action("org_mappings.meta_return")<cr>', {
  silent = true,
  buffer = true,
})
vim.treesitter.start()

-- Give the headline under the cursor (or the file, if above all headlines) an
-- ID, which makes it an org-roam node. An existing ID is kept.
vim.keymap.set("n", "<leader>nI", function()
  local files = require("orgmode").files
  local node = files:get_closest_headline_or_nil() or files:get_current_file()
  vim.notify("ID: " .. node:id_get_or_create())
end, { buffer = true, desc = "Create org ID at cursor" })
