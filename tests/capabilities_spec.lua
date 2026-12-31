local capabilities = require("user.capabilities")
local lazy = require("lazy.core.config")

local function find(list, field, value)
  for _, item in ipairs(list) do
    if item[field] == value then
      return item
    end
  end
end

local function fake_plugin(name, config)
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  lazy.plugins[name] = { name = name, dir = dir, config = config, _ = { installed = true } }
end

test("load_all reports a broken plugin and still loads the rest", function()
  assert(not lazy.plugins["org-roam.nvim"]._.loaded, "expected a plugin that starts unloaded")
  fake_plugin("aaa-broken", function()
    error("boom")
  end)
  local try = require("lazy.core.util").try
  local failures = capabilities.load_all()
  assert(failures["aaa-broken"]:find("boom"), vim.inspect(failures))
  assert(vim.tbl_count(failures) == 1, vim.inspect(failures))
  assert(lazy.plugins["org-roam.nvim"]._.loaded)
  assert(not lazy.plugins["kulala.nvim"]._.loaded, "loading kulala fetches a grammar")
  assert(require("org-roam").config.database.persist == false, "headless runs must not save org-roam's database")
  assert(require("lazy.core.util").try == try, "lazy's error handler was not restored")
  vim.wait(200)
  assert(next(capabilities.load_all()) == nil, "second call should have nothing to do")
  local path = vim.fn.tempname()
  capabilities.dump(path, 0)
  local dumped = vim.json.decode(table.concat(vim.fn.readfile(path), "\n")).plugins["aaa-broken"]
  assert(dumped.state == "failed" and dumped.error:find("boom"), vim.inspect(dumped))
  lazy.plugins["aaa-broken"] = nil
end)

test("commands carry the plugin that defines them", function()
  local commands = capabilities.collect(0).commands
  assert(find(commands, "name", "TableModeRealign").plugin == "vim-table-mode")
  assert(find(commands, "name", "Git").plugin == "vim-fugitive")
  local neogit = find(commands, "name", "Neogit")
  assert(neogit.plugin == "neogit" and neogit.desc == "Open Neogit", vim.inspect(neogit))
  assert(vim.uv.fs_stat(neogit.source), vim.inspect(neogit))
end)

test("keymaps include <Plug> actions and follow what they call", function()
  local keymaps = capabilities.collect(0).keymaps
  assert(find(keymaps, "lhs", "<Plug>(leap-forward)").plugin == "leap.nvim")
  assert(find(keymaps, "lhs", "s").plugin == "leap.nvim")
  assert(find(keymaps, "lhs", "Y").plugin == "neovim")
  assert(find(keymaps, "lhs", "grt").plugin == "neovim")
  assert(find(keymaps, "lhs", "<Space>fb").desc == "Buffers")
end)

test("keymaps with a callback have a source line", function()
  local item = find(capabilities.collect(0).keymaps, "lhs", "<Space>fP")
  assert(item.plugin == "config", vim.inspect(item))
  assert(vim.endswith(item.source, "leader/f.lua") and item.line > 0, vim.inspect(item))
end)

test("buffer-local commands and keymaps are included and marked", function()
  vim.keymap.set("n", "gzz", "<Cmd>echo 1<CR>", { buffer = 0 })
  vim.api.nvim_buf_create_user_command(0, "LocalOnly", "echo 1", {})
  local result = capabilities.collect(0)
  assert(find(result.keymaps, "lhs", "gzz").buffer_local)
  assert(find(result.commands, "name", "LocalOnly").buffer_local)
end)

test("every keymap has an owner, and Vimscript ones a line", function()
  local keymaps = capabilities.collect(0).keymaps
  assert(find(keymaps, "lhs", "<Space>fs").plugin == "config")
  local realign = find(keymaps, "lhs", "<Plug>(table-mode-realign)")
  assert(realign.line and realign.line > 0, vim.inspect(realign))
end)

test("a keymap to a Neovim function keeps that function's source", function()
  vim.keymap.set("n", "gzh", vim.lsp.buf.hover)
  local item = find(capabilities.collect(0).keymaps, "lhs", "gzh")
  assert(vim.endswith(item.source, "lsp/buf.lua") and item.line > 0, vim.inspect(item))
end)

test("which-key's own trigger keymaps are left out", function()
  vim.keymap.set("n", "gzw", "<Nop>", { buffer = 0, desc = "which-key-trigger marks" })
  assert(not find(capabilities.collect(0).keymaps, "lhs", "gzw"))
end)

test("a keymap without a description shows the function it calls", function()
  vim.keymap.set("n", "gzd", vim.lsp.buf.definition)
  local item = find(capabilities.collect(0).keymaps, "lhs", "gzd")
  assert(item.code:find("function M.definition", 1, true), vim.inspect(item))
end)

test("dump writes JSON with plugin details", function()
  local path = vim.fn.tempname()
  capabilities.dump(path, 0)
  local data = vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
  local plugin = data.plugins["vim-table-mode"]
  assert(vim.uv.fs_stat(plugin.dir) and #plugin.docs > 0 and #plugin.commit == 40, vim.inspect(plugin))
  assert(plugin.state == "enabled" and not plugin.note)
  assert(data.plugins["kulala.nvim"].note)
  assert(data.plugins["yanky.nvim"].loads_on:find("keys=.*p"), data.plugins["yanky.nvim"].loads_on)
  assert(data.plugins["telescope.nvim"].loads_on == "event=VeryLazy")
  assert(data.plugins["mini.nvim"].loads_on == "startup")
  assert(#data.commands > 200 and #data.keymaps > 200)
end)
