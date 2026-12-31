local mx = require("user.mx")

require("user.capabilities").load_all()
vim.wait(200)

local function find(items, name)
  for _, item in ipairs(items) do
    if item.name == name then
      return item
    end
  end
end

-- Feed pending keys, then report the command line if one is being typed.
local function choose(item)
  vim.g.mx_result = nil
  vim.g.mx_cmdline = nil
  vim.keymap.set("c", "<F12>", function()
    vim.g.mx_cmdline = vim.fn.getcmdline()
    return "<C-c>"
  end, { expr = true })
  mx.choose(item)
  vim.wait(50)
  vim.api.nvim_feedkeys(vim.keycode("<F12>"), "tx", false)
end

test("items cover built-in commands, commands, keymaps and <Plug>", function()
  local items = mx.items(0)
  for _, name in ipairs({ "vsplit", "TableModeRealign", "<Space>fb", "<Plug>(leap-forward)" }) do
    assert(find(items, name), "missing " .. name)
  end
  assert(find(items, "TableModeRealign").text:find("vim-table-mode", 1, true))
end)

test("an existing key is shown next to its command and <Plug> action", function()
  vim.keymap.set("n", "gzt", "<Cmd>TableModeRealign<CR>")
  local items = mx.items(0)
  assert(find(items, "TableModeRealign").text:find("gzt", 1, true))
  assert(find(items, "<Plug>(leap-forward)").key == "s")
end)

test("a key is only shown for a command it runs as is", function()
  vim.keymap.set("n", "gz1", "<Cmd>lua print(1)<CR>")
  vim.keymap.set("n", "gz2", ":<C-U>Neogit<CR>")
  local items = mx.items(0)
  assert(not find(items, "lua").key, find(items, "lua").key)
  assert(find(items, "Neogit").key, "expected a key for :Neogit")
end)

test("searching 'table align' finds the realign command", function()
  local items = mx.items(0)
  local texts = vim.tbl_map(function(item)
    return item.text
  end, items)
  local query = vim.split("table align", "")
  local inds = vim.tbl_keys(texts)
  table.sort(inds)
  if vim.o.ignorecase then
    texts = vim.tbl_map(string.lower, texts)
  end
  local matches = MiniPick.default_match(texts, inds, query, { sync = true })
  local names = vim.tbl_map(function(i)
    return items[i].name
  end, matches)
  assert(vim.list_contains(vim.list_slice(names, 1, 10), "TableModeRealign"), vim.inspect(vim.list_slice(names, 1, 10)))
end)

test("a buffer-local keymap replaces the global one", function()
  vim.keymap.set("n", "gzl", "<Cmd>echo 'global'<CR>", { desc = "global one" })
  vim.keymap.set("n", "gzl", "<Cmd>echo 'local'<CR>", { desc = "local one", buffer = 0 })
  local found = vim.tbl_filter(function(item)
    return item.name == "gzl"
  end, mx.items(0))
  assert(#found == 1 and found[1].text:find("local one"), vim.inspect(found))
end)

test("choosing a no-argument command runs it", function()
  vim.api.nvim_create_user_command("MxNone", "let g:mx_result = 'ran'", {})
  choose(find(mx.items(0), "MxNone"))
  assert(vim.g.mx_result == "ran")
end)

test("choosing a command with arguments prefills it without running", function()
  vim.api.nvim_create_user_command("MxArgs", "let g:mx_result = 'ran'", { nargs = "*" })
  choose(find(mx.items(0), "MxArgs"))
  assert(vim.g.mx_result == nil)
  assert(vim.g.mx_cmdline == "MxArgs ", vim.inspect(vim.g.mx_cmdline))
end)

test("choosing a keymap or <Plug> action triggers it", function()
  vim.keymap.set("n", "<Plug>(mx-test)", "<Cmd>let g:mx_result = 'plug'<CR>")
  vim.keymap.set("n", "<leader>zz", "<Plug>(mx-test)", { remap = true })
  choose(find(mx.items(0), "<Plug>(mx-test)"))
  assert(vim.g.mx_result == "plug")
  choose(find(mx.items(0), "<Space>zz"))
  assert(vim.g.mx_result == "plug")
end)

test("previews work with and without a source line", function()
  local items = mx.items(0)
  for _, name in ipairs({ "vsplit", "<Space>fP" }) do
    local buf = vim.api.nvim_create_buf(false, true)
    mx.preview(buf, find(items, name))
    assert(vim.api.nvim_buf_line_count(buf) > 1, name)
  end
end)

test("<M-x> opens the picker", function()
  local name
  vim.api.nvim_create_autocmd("User", {
    pattern = "MiniPickStart",
    once = true,
    callback = function()
      name = MiniPick.get_picker_opts().source.name
      vim.api.nvim_input("<Esc>")
    end,
  })
  vim.fn.maparg("<M-x>", "n", false, true).callback()
  assert(name == "M-x", vim.inspect(name))
end)
