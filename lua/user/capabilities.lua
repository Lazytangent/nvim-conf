-- Collects everything the config and its plugins currently offer: commands,
-- keymaps and <Plug> actions, with the plugin and source line behind each.
-- Used by the <M-x> picker (user.mx) and by the nvim-config Claude skill.
local M = {}

local modes = { "n", "x", "s", "o", "i", "c", "t" }

-- Left unloaded because setup() does more than set up. They still show up in
-- dump(), with their docs.
M.skip = {
  ["kulala.nvim"] = "setup() fetches and compiles a tree-sitter grammar; it adds no commands or global keymaps",
}

-- Every failure so far. A failed plugin counts as loaded, so a later load_all()
-- won't see it again.
local failed = {}

---Load every enabled plugin that lazy.nvim hasn't loaded yet, except `M.skip`.
---@return table<string, string> failures new error messages by plugin name
M.load_all = function()
  local util = require("lazy.core.util")
  local plugins = require("lazy.core.config").plugins
  local failures = {}

  local names = {}
  for name, plugin in pairs(plugins) do
    if not plugin._.loaded and plugin._.cond ~= false and not M.skip[name] then
      table.insert(names, name)
    end
  end
  table.sort(names)

  -- lazy.nvim catches plugin errors and only notifies about them later, so
  -- record them where they are caught.
  local current
  local try, report = util.try, util.error
  local record = function(err)
    failures[current] = failures[current] or tostring(err)
    failed[current] = failures[current]
  end
  util.try = function(fn, opts)
    opts = type(opts) == "string" and { msg = opts } or opts or {}
    return try(fn, vim.tbl_extend("force", opts, { on_error = record }))
  end
  util.error = record

  for _, name in ipairs(names) do
    current = name
    local ok, err = pcall(require("lazy").load, { plugins = { name } })
    if not ok then
      record(err)
    end
  end

  util.try, util.error = try, report

  -- org-roam saves its database after loading. A headless run may exit halfway
  -- through that and corrupt it, so don't save from one.
  if #vim.api.nvim_list_uis() == 0 and package.loaded["org-roam"] then
    require("org-roam").config.database.persist = false
  end
  return failures
end

---Build a function that names the owner of a source file.
local owner_finder = function()
  local roots = {}
  local add = function(dir, name)
    table.insert(roots, { dir = vim.fs.normalize(dir), name = name })
    local real = vim.uv.fs_realpath(dir)
    if real and real ~= roots[#roots].dir then
      table.insert(roots, { dir = real, name = name })
    end
  end
  for name, plugin in pairs(require("lazy.core.config").plugins) do
    add(plugin.dir, name)
  end
  add(vim.fn.stdpath("config"), "config")
  add(vim.env.VIMRUNTIME, "neovim")

  return function(path)
    if not path then
      return nil
    end
    for _, root in ipairs(roots) do
      if vim.startswith(path, root.dir .. "/") then
        return root.name
      end
    end
  end
end

-- Lua built into the nvim binary has sources like "@vim/_core/defaults.lua".
local builtin_source = function(callback)
  return type(callback) == "function" and vim.startswith(debug.getinfo(callback, "S").source, "@vim/")
end

---@return string? path, integer? line
local callback_source = function(callback)
  if type(callback) ~= "function" then
    return nil, nil
  end
  local info = debug.getinfo(callback, "S")
  local path = info.source:match("^@(/.*)")
  return path, path and info.linedefined
end

---Build a function that reads one line of a source file, for keymaps that have
---nothing else to describe them.
local line_reader = function()
  local files = {}
  return function(path, line)
    if not files[path] then
      local ok, lines = pcall(vim.fn.readfile, path)
      files[path] = ok and lines or {}
    end
    return files[path][line] and vim.trim(files[path][line]) or nil
  end
end

---The command an rhs runs, if it runs one directly.
---@param rhs string?
---@return string? name
---@return boolean? whole true when the rhs is just that command, with no arguments
M.command_in = function(rhs)
  local command = (rhs or ""):match("^<[Cc][Mm][Dd]>%s*(.*)") or (rhs or ""):match("^:%s*(.*)")
  if not command then
    return nil
  end
  command = command:gsub("^<[Cc]%-[Uu]>%s*", "")
  local name = command:match("^%a%w*")
  return name, name ~= nil and command:sub(#name + 1):lower() == "<cr>"
end

---@param buf integer
---@return { commands: table[], keymaps: table[] }
M.collect = function(buf)
  local owner = owner_finder()
  local read_line = line_reader()
  local scripts = {}
  for _, script in ipairs(vim.fn.getscriptinfo()) do
    scripts[script.sid] = vim.fs.normalize(script.name)
  end

  local commands, by_name = {}, {}
  local add_commands = function(found, buffer_local)
    for name, command in pairs(found) do
      if type(name) == "string" then
        local source, line = callback_source(command.callback)
        local plugin = owner(source)
        -- Prefer the script that defined it when the callback is a wrapper from
        -- Neovim itself.
        if not plugin or plugin == "neovim" then
          local script = scripts[command.script_id]
          if script then
            source, line, plugin = script, nil, owner(script)
          end
        end
        local item = {
          name = name,
          desc = command.desc ~= "" and command.desc or nil,
          definition = command.definition ~= "" and command.definition or nil,
          nargs = command.nargs,
          plugin = plugin or "unknown",
          source = source,
          line = line,
          buffer_local = buffer_local,
        }
        table.insert(commands, item)
        by_name[name] = item
      end
    end
  end
  add_commands(vim.api.nvim_get_commands({}), false)
  add_commands(vim.api.nvim_buf_get_commands(buf, {}), true)

  local keymaps, merged, plugs = {}, {}, {}
  local add_keymaps = function(found, mode, buffer_local)
    for _, map in ipairs(found) do
      if not vim.startswith(map.desc or "", "which-key-trigger") then
        local lhs = vim.fn.keytrans(map.lhsraw or map.lhs)
        local source, line = callback_source(map.callback)
        local plugin = owner(source)
        local rhs = map.rhs ~= "" and map.rhs or nil
        local code = not map.desc and not rhs and source and read_line(source, line) or nil
        if not plugin or plugin == "neovim" then
          local script = scripts[map.sid]
          if vim.startswith(map.desc or "", ":help ") then
            plugin = "neovim"
          elseif script then
            plugin = owner(script)
            if not source then
              source, line = script, map.lnum > 0 and map.lnum or nil
            end
          elseif builtin_source(map.callback) then
            plugin = "neovim"
          elseif rhs then
            -- Neovim doesn't record where Lua sets a text mapping (which-key
            -- sets these). Its own ones are caught above.
            plugin = "config"
          end
        end
        local id = table.concat(
          { lhs, rhs or "", map.desc or "", code or "", source or "", line or "", tostring(buffer_local) },
          "\0"
        )
        local item = merged[id]
        if item then
          table.insert(item.modes, mode)
        else
          item = {
            lhs = lhs,
            keys = map.lhsraw or vim.keycode(map.lhs),
            modes = { mode },
            desc = map.desc,
            rhs = rhs,
            code = code,
            plugin = plugin or "unknown",
            source = source,
            line = line,
            buffer_local = buffer_local,
          }
          merged[id] = item
          table.insert(keymaps, item)
          if vim.startswith(lhs, "<Plug>") then
            plugs[lhs] = item
          end
        end
      end
    end
  end
  for _, mode in ipairs(modes) do
    add_keymaps(vim.api.nvim_buf_get_keymap(buf, mode), mode, true)
    add_keymaps(vim.api.nvim_get_keymap(mode), mode, false)
  end

  -- A mapping made by a plugin's setup() is recorded against init.lua, so name
  -- the owner of the command or <Plug> action it calls instead.
  for _, item in ipairs(keymaps) do
    local target = plugs[item.rhs] or by_name[(M.command_in(item.rhs))]
    if target and target ~= item then
      item.plugin = target.plugin
    end
  end

  table.sort(commands, function(a, b)
    return a.name < b.name
  end)
  return { commands = commands, keymaps = keymaps }
end

---When lazy.nvim loads a plugin in a normal session.
---@return string
local loads_on = function(plugin)
  if not plugin.lazy then
    return "startup"
  end
  local triggers = {}
  for _, kind in ipairs({ "event", "ft", "cmd", "keys" }) do
    local values = {}
    for _, value in ipairs(require("lazy.core.plugin").values(plugin, kind, true) or {}) do
      table.insert(values, type(value) == "table" and (value[1] or value.event) or value)
    end
    if #values > 0 then
      table.insert(triggers, kind .. "=" .. table.concat(vim.iter(values):flatten():totable(), ","))
    end
  end
  return #triggers > 0 and table.concat(triggers, " ") or "when another plugin or require() needs it"
end

---Load everything and write it all to `path` as JSON. Call it after VimEnter:
---which-key only registers its mappings from then on.
---@param path string
---@param buf integer
M.dump = function(path, buf)
  local config = require("lazy.core.config")
  M.load_all()
  -- Let work that plugins scheduled while loading finish, such as which-key's.
  vim.wait(200)
  local result = M.collect(buf)
  for _, item in ipairs(result.keymaps) do
    item.keys = nil -- raw bytes, not valid JSON text
  end

  local plugins = vim.empty_dict()
  local add_plugins = function(list, state)
    for name, plugin in pairs(list) do
      local docs = vim.fn.glob(plugin.dir .. "/doc/*.txt", true, true)
      vim.list_extend(docs, vim.fn.glob(plugin.dir .. "/README*", true, true))
      local git = vim.uv.fs_stat(plugin.dir) and require("lazy.manage.git").info(plugin.dir)
      plugins[name] = {
        dir = plugin.dir,
        docs = docs,
        commit = git and git.commit or nil,
        state = failed[name] and "failed" or plugin._.cond == false and "disabled" or state,
        note = not plugin._.loaded and M.skip[name] or nil,
        error = failed[name],
        loads_on = state == "enabled" and loads_on(plugin) or nil,
      }
    end
  end
  add_plugins(config.spec.disabled, "disabled")
  add_plugins(config.plugins, "enabled")
  result.plugins = plugins

  vim.fn.writefile({ vim.json.encode(result) }, path)
end

return M
