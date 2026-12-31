# M-x picker and nvim-config skill

## Intent

Answer "can my plugins already do this, and how do I reach it easily?" The model
is Emacs' `M-x`, which is missed when wondering whether something is already possible.

## Approaches

- **A. Claude skill only.** Handles vague questions, unbound features and disabled
  options. Slower than a picker.
- **B. Picker only.** Instant, but matches names and descriptions only.
- **C. Both, sharing one collector (chosen).** Most complete; adds code to
  the config as well as a skill.

## Parts

### 1. Collector: `lua/user/capabilities.lua`

- Loads every enabled lazy.nvim plugin that isn't loaded yet, reporting failures
  rather than hiding them.
- Returns global and current-buffer commands, keymaps and `<Plug>` mappings. Each
  has its name, description or definition, modes, source file and line where
  available, and owning plugin (or "config" / "neovim").
- Can write the result as JSON for the skill, along with each plugin's directory,
  docs, installed commit, and whether it is disabled.

### 2. Picker: `<M-x>` in normal mode

    > table align
    :TableModeRealign       vim-table-mode   call tablemode#table#Realign('.')
    <Plug>(...)             vim-table-mode   ...

- Uses mini.pick, like the existing finders.
- Lists commands (including built-in Ex commands), normal-mode keymaps and `<Plug>`
  actions. Shows a command's existing key when a mapping's text reveals it.
- Choosing a command that takes no arguments runs it; any other command is placed on
  the command line to finish. Choosing a mapping or `<Plug>` action triggers it.
- `<leader>fc` and `<leader>fk` stay as they are.

### 3. Skill: `~/.claude/skills/nvim-config/`

- Works from any project. Runs the collector in headless nvim on each use (about 4s),
  with a file open, since some plugins only map keys then.
- Also searches the config's text, for things nvim can't list such as keys in a hydra.
- Order of checks: already mapped; available but unmapped; available through an
  option or Lua function; not available, so name a plugin that would add it.
- Confirms claims against the installed docs or source, never memory alone.
- Answers with: yes/no, how to use it now, existing key or suggested mapping, source.
- Also covers "what does this plugin offer that I'm not using?" and "what does this
  key or command do?"

## Constraints and calls made by Claude

- First `<M-x>` of a session loads the remaining lazy plugins (20 today, about 0.1s),
  instead of keeping a cache that could go stale.
- kulala.nvim is left out of that: loading it fetches and compiles a tree-sitter grammar,
  and it adds no commands or global keymaps.
- Headless runs turn off org-roam's saving, since exiting mid-save can corrupt its database.
- The skill is read-only: it suggests mappings and edits config only when asked.
- No saved plugin summaries, since plugins update often.

## Non-goals

Update digests, overlap/unused-plugin audits, and insert/visual-mode `<M-x>`.

## Verification

- Headless checks: a lazy plugin's command appears with the right owner, a `<Plug>`
  action and a buffer-local mapping appear, a broken plugin is reported, and each
  picker choice does the right thing.
- Skill checks: ask real questions with and without the skill, including one whose
  answer is "not available".
