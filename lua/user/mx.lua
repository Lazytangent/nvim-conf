-- Emacs-style M-x: search every command, keymap and <Plug> action at once,
-- including those of plugins lazy.nvim hasn't loaded yet.
local capabilities = require("user.capabilities")

local M = {}

local pad = function(text, width)
  return text .. string.rep(" ", width - vim.fn.strdisplaywidth(text))
end

---@param buf integer
---@return table[]
M.items = function(buf)
  local found = capabilities.collect(buf)
  local items, seen, keys = {}, {}, {}

  local maps = vim.tbl_filter(function(map)
    return vim.list_contains(map.modes, "n")
  end, found.keymaps)
  -- Buffer-local entries come first so they win over global ones.
  local local_first = function(list)
    local first, rest = {}, {}
    for _, item in ipairs(list) do
      table.insert(item.buffer_local and first or rest, item)
    end
    return vim.list_extend(first, rest)
  end

  for _, map in ipairs(local_first(maps)) do
    local target = map.rhs and (map.rhs:match("^<Plug>.*") or capabilities.command_in(map.rhs))
    if target and not keys[target] and not vim.startswith(map.lhs, "<Plug>") then
      keys[target] = map.lhs
    end
  end

  local add = function(item)
    if not seen[item.kind .. item.name] then
      seen[item.kind .. item.name] = true
      item.key = keys[item.name]
      table.insert(items, item)
    end
  end

  for _, command in ipairs(local_first(found.commands)) do
    add({
      kind = "command",
      name = command.name,
      nargs = command.nargs,
      plugin = command.plugin,
      detail = command.desc or command.definition,
      path = command.source,
      lnum = command.line,
    })
  end
  for _, map in ipairs(local_first(maps)) do
    add({
      kind = "keymap",
      name = map.lhs,
      keys = map.keys,
      plugin = map.plugin,
      detail = map.desc or map.rhs or map.code,
      path = map.source,
      lnum = map.line,
    })
  end
  for _, name in ipairs(vim.fn.getcompletion("", "command")) do
    add({ kind = "command", name = name, plugin = "neovim" })
  end

  for _, item in ipairs(items) do
    local label = (item.kind == "command" and ":" or "") .. item.name
    if item.key then
      label = label .. " (" .. item.key .. ")"
    end
    local detail = (item.detail or ""):gsub("%s+", " ")
    item.text = pad(label, 36) .. " " .. pad(item.plugin, 22) .. " " .. detail
  end
  return items
end

M.choose = function(item)
  local keys, flags
  if item.kind == "command" then
    -- Same rule as mini.extra's picker: only run what can't take arguments.
    keys, flags = ":" .. item.name .. (item.nargs == "0" and "\r" or " "), "nt"
  else
    keys, flags = item.keys, "mt"
  end
  -- Wait for the picker to close, so this lands in the original window.
  vim.schedule(function()
    vim.api.nvim_feedkeys(keys, flags, false)
  end)
end

M.preview = function(buf, item)
  if item.path and item.lnum and vim.uv.fs_stat(item.path) then
    return MiniPick.default_preview(buf, item)
  end
  local shown = vim.tbl_extend("force", item, { keys = vim.NIL, text = vim.NIL })
  local shown = vim.tbl_extend("force", {}, item)
  shown.keys, shown.text = nil, nil
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(vim.inspect(shown), "\n"))
end

M.open = function()
  local buf = vim.api.nvim_get_current_buf()
  local failures = capabilities.load_all()
  if next(failures) then
    local names = vim.tbl_keys(failures)
    table.sort(names)
    vim.notify("M-x: failed to load " .. table.concat(names, ", "), vim.log.levels.WARN)
  end
  MiniPick.start({
    source = { name = "M-x", items = M.items(buf), choose = M.choose, preview = M.preview },
  })
end

return M
