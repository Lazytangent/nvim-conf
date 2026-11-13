local luasnip_config = {
  "L3MON4D3/LuaSnip",
  config = function()
    local ls = require("luasnip")
    local s = ls.snippet
    local p = require("luasnip.extras").partial
    local i = ls.insert_node
    local sn = ls.snippet_node

    ls.setup({
      enable_autosnippets = true,
      history = true,
      update_events = "TextChangedI",
      store_selection_keys = "<Tab>",
      load_ft_func = require("luasnip.extras.filetype_functions").extend_load_ft({
        cpp = { "c" },
        typescript = { "javascript" },
        typescriptreact = { "javascript" },
      }),
      snip_env = {
        autosnippet = ls.extend_decorator.apply(s, { snippetType = "autosnippet" }),
        tex = {
          in_math = function()
            return vim.fn["vimtex#syntax#in_mathzone"]() == 1
          end,
        },
        get_visual = function(_, parent)
          if #parent.snippet.env.LS_SELECT_RAW > 0 then
            return sn(nil, i(1, parent.snippet.env.LS_SELECT_RAW))
          else
            return sn(nil, i(1, ""))
          end
        end,
      },
    })

    ls.log.set_loglevel("info")

    local function bash(_, _, command)
      local file = io.popen(command, "r")
      if file == nil then
        return
      end

      local res = {}
      for line in file:lines() do
        table.insert(res, line)
      end
      return res
    end

    local function yesterday()
      local date = os.time() - 24 * 60 * 60
      return os.date("%Y-%m-%d", date)
    end

    local all = {
      s(";bash", p(bash, {}, { user_args = { "ls" } })),
      s(";year", p(os.date, "%Y")),
      s("today", p(os.date, "%Y-%m-%d")),
      s("yesterday", p(yesterday)),
    }

    ls.add_snippets("all", all)

    require("luasnip.loaders.from_vscode").lazy_load()
    require("luasnip.loaders.from_snipmate").lazy_load()
    require("luasnip.loaders.from_lua").lazy_load({ paths = { "~/.config/nvim/snippets" } })

    ls.filetype_extend("ruby", { "rails" })
    ls.filetype_extend("html", { "twig" })
    ls.filetype_extend("cpp", { "c" })
  end,
}

return {
  -- {
  --   "hrsh7th/nvim-cmp",
  --   config = function()
  --     -- local cmp_autopairs = require('nvim-autopairs.completion.cmp')
  --     local cmp = require('cmp')
  --     local luasnip = require('luasnip')

  --     local has_words_before = function()
  --       local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  --       return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
  --     end

  --     -- cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())

  --     local beancount_src = {
  --       name = 'beancount',
  --       option = {
  --         account = '~/.local/src/beancount/account.bean',
  --       },
  --     }

  --     cmp.setup {
  --       mapping = cmp.mapping.preset.insert({
  --         ['<C-p>'] = cmp.mapping.select_prev_item(),
  --         ['<C-n>'] = cmp.mapping.select_next_item(),
  --         ['<C-u>'] = cmp.mapping.scroll_docs(-4),
  --         ['<C-d>'] = cmp.mapping.scroll_docs(4),
  --         ['<C-g>'] = cmp.mapping.close(),
  --         ['<C-y>'] = cmp.mapping.confirm({
  --           behavior = cmp.ConfirmBehavior.Replace,
  --           select = true,
  --         }),
  --         ['<C-f>'] = cmp.mapping(function(fallback)
  --           if luasnip.jumpable(1) then
  --             luasnip.jump(1)
  --           else
  --             fallback()
  --           end
  --         end, { "i", "s" }),
  --         ["<Tab>"] = cmp.mapping(function(fallback)
  --           if cmp.visible() then
  --             cmp.select_next_item()
  --           elseif luasnip.expand_or_locally_jumpable() then
  --             luasnip.expand_or_jump()
  --           elseif has_words_before() then
  --             cmp.complete()
  --           else
  --             fallback()
  --           end
  --         end, { "i", "s" }),
  --         ["<S-Tab>"] = cmp.mapping(function(fallback)
  --           if cmp.visible() then
  --             cmp.select_prev_item()
  --           elseif luasnip.jumpable(-1) then
  --             luasnip.jump(-1)
  --           else
  --             fallback()
  --           end
  --         end, { "i", "s" }),
  --         ["<CR>"] = cmp.mapping({
  --           i = cmp.mapping.confirm({ select = true }),
  --           c = cmp.mapping.confirm({ select = false }),
  --         }),
  --         ["<C-x><C-n>"] = cmp.mapping.complete({
  --           config = {
  --             sources = {
  --               { name = 'nvim_lsp' },
  --               { name = 'nvim_lsp_document_symbol' },
  --             },
  --           },
  --         }),
  --         ["<C-x>s"] = cmp.mapping.complete({
  --           config = {
  --             sources = {
  --               { name = "luasnip" },
  --             },
  --           },
  --         }),
  --         ["<C-x>S"] = cmp.mapping.complete({
  --           config = {
  --             sources = {
  --               { name = "spell" },
  --             },
  --           },
  --         }),
  --         ["<C-x><C-o>"] = cmp.mapping.complete(),
  --         ["<C-x><C-b>"] = cmp.mapping.complete({
  --           config = {
  --             sources = {
  --               { name = "buffer" },
  --             },
  --           },
  --         }),
  --         ["<C-x><C-p>"] = cmp.mapping.complete({
  --           config = {
  --             sources = {
  --               { name = "path" },
  --             },
  --           },
  --         }),
  --         ["<C-x><C-r>"] = cmp.mapping.complete({
  --           config = {
  --             sources = {
  --               { name = "rg" },
  --             },
  --           },
  --         }),
  --         ["<C-x><C-x>"] = cmp.mapping.complete({
  --           config = {
  --             sources = cmp.config.sources({
  --               { name = "omni" },
  --             }),
  --           },
  --         }),
  --         ["<C-x><C-d>"] = cmp.mapping.complete({
  --           config = {
  --             sources = cmp.config.sources({
  --               { name = "copilot" },
  --             }),
  --           },
  --         }),
  --       }),
  --       sources = {
  --         { name = "copilot", group_index = 2 },
  --         { name = "nvim_lsp" },
  --         { name = 'nvim_lsp_signature_help' },
  --         { name = "luasnip" },
  --         { name = "nvim_lua" },
  --         { name = "buffer" },
  --         { name = 'rg' },
  --         { name = 'treesitter' },
  --         { name = 'git' },
  --         { name = "calc" },
  --         { name = "latex_symbols" },
  --         { name = 'nvim_lsp_document_symbol' },
  --         { name = "dotenv" },
  --         { name = 'orgmode' },
  --         { name = 'vim-dadbod-completion' },
  --         { name = "crates" },
  --         { name = "natdat" },
  --         beancount_src,
  --       },
  --       snippet = {
  --         expand = function(args)
  --           luasnip.lsp_expand(args.body)
  --         end
  --       },
  --       sorting = {
  --         comparators = {
  --           cmp.config.compare.offset,
  --           cmp.config.compare.exact,
  --           cmp.config.compare.score,
  --           require('cmp-under-comparator').under,
  --           cmp.config.compare.kind,
  --           cmp.config.compare.sort_text,
  --           cmp.config.compare.length,
  --           cmp.config.compare.order,
  --         },
  --       },
  --       experimental = {
  --         ghost_text = true,
  --       },
  --       formatting = {
  --         format = require('lspkind').cmp_format({
  --           mode = "text_symbol",
  --           menu = ({
  --             buffer = "[Buffer]",
  --             ripgrep = "[Rg]",
  --             rg = "[Rg]",
  --             nvim_lsp = "[LSP]",
  --             luasnip = "[LuaSnip]",
  --             nvim_lua = "[Nvim Lua]",
  --             latex_symbols = "[Latex]",
  --             natdat = "[Date]",
  --             ["vim-dadbod-completion"] = "[DB]",
  --             Copliot = "[Copilot]",
  --           }),
  --         }),
  --       },
  --       completion = {
  --         autocomplete = false,
  --       },
  --     }

  --     cmp.setup.filetype('gitcommit', {
  --       sources = cmp.config.sources({
  --         { name = 'buffer' },
  --       }),
  --     })

  --     cmp.setup.filetype('sql', {
  --       mapping = cmp.mapping.preset.insert({
  --         ["<C-x><C-n>"] = cmp.mapping.complete({
  --           config = {
  --             sources = cmp.config.sources({
  --               { name = "vim-dadbod-completion" },
  --               { name = "sql" },
  --               { name = 'nvim_lsp' },
  --               { name = 'nvim_lsp_document_symbol' },
  --             }),
  --           },
  --         }),
  --       }),
  --     })

  --     cmp.setup.filetype('beancount', {
  --       mapping = cmp.mapping.preset.insert({
  --         ["<C-x><C-n>"] = cmp.mapping.complete({
  --           config = {
  --             sources = cmp.config.sources({
  --               beancount_src,
  --             }),
  --           },
  --         }),
  --       }),
  --     })

  --     cmp.setup.filetype('tex', {
  --       mapping = cmp.mapping.preset.insert({
  --         ["<C-x><C-n>"] = cmp.mapping.complete({
  --           config = {
  --             sources = cmp.config.sources({
  --               { name = "nvim_lsp" },
  --               { name = "luasnip" },
  --               { name = "buffer" },
  --               { name = 'rg' },
  --               { name = 'git' },
  --               { name = "calc" },
  --               { name = "latex_symbols" },
  --               { name = 'nvim_lsp_document_symbol' },
  --               { name = "natdat" },
  --             }),
  --           },
  --         }),
  --       }),
  --     })

  --     cmp.setup.cmdline('/', {
  --       mapping = cmp.mapping.preset.cmdline({}),
  --       sources = cmp.config.sources({
  --         { name = 'nvim_lsp_document_symbol' },
  --       },{
  --         { name = "buffer" },
  --       }),
  --       completion = {
  --         autocomplete = { 'InsertEnter', 'TextChanged' },
  --       },
  --     })

  --     cmp.setup.cmdline('?', {
  --       mapping = cmp.mapping.preset.cmdline({}),
  --       sources = {
  --         { name = "buffer" },
  --       },
  --       completion = {
  --         autocomplete = { 'InsertEnter', 'TextChanged' },
  --       },
  --     })

  --     cmp.setup.cmdline(':', {
  --       mapping = cmp.mapping.preset.cmdline({}),
  --       sources = {
  --         { name = 'path' },
  --         { name = "cmdline" },
  --       },
  --       completion = {
  --         autocomplete = { 'InsertEnter', 'TextChanged' },
  --       },
  --       formatting = {
  --         format = require('lspkind').cmp_format({
  --           mode = "test_symbol",
  --           menu = ({
  --             path = "[Path]",
  --             cmdline = "[Cmdline]",
  --           })
  --         }),
  --       },
  --     })
  --   end,
  --   dependencies = {
  --     "f3fora/cmp-spell",
  --     "hrsh7th/cmp-calc",
  --     { "iguanacucumber/mag-buffer", name = "cmp-buffer" },
  --     { "iguanacucumber/mag-cmdline", name = "cmp-cmdline" },
  --     { "iguanacucumber/mag-nvim-lsp", name = "cmp-nvim-lsp" },
  --     { "iguanacucumber/mag-nvim-lua", name = "cmp-nvim-lua" },
  --     "hrsh7th/cmp-nvim-lsp-signature-help",
  --     "hrsh7th/cmp-nvim-lua",
  --     "hrsh7th/cmp-omni",
  --     "hrsh7th/cmp-path",
  --     "kdheepak/cmp-latex-symbols",
  --     "lukas-reineke/cmp-rg",
  --     "lukas-reineke/cmp-under-comparator",
  --     "onsails/lspkind-nvim",
  --     "ray-x/cmp-treesitter",
  --     "ray-x/cmp-sql",
  --     "saadparwaiz1/cmp_luasnip",
  --     "petertriho/cmp-git",
  --     "SergioRibera/cmp-dotenv",
  --     luasnip_config,
  --     {
  --       "Gelio/cmp-natdat",
  --       config = true,
  --     },
  --     "crispgm/cmp-beancount",
  --   },
  -- },
  -- {
  --   'hrsh7th/nvim-deck',
  --   config = function()
  --     require('deck.easy').setup()
  --     local deck = require('deck')

  --     vim.api.nvim_create_autocmd('User', {
  --       pattern = 'DeckStart',
  --       callback = function(event)
  --         ---@deck.Context
  --         local ctx = event.data.ctx

  --         ctx.keymap('n', '<Tab>', deck.action_mapping('choose_action'))
  --         ctx.keymap('n', '<C-l>', deck.action_mapping('refresh'))
  --         ctx.keymap('n', 'i', deck.action_mapping('prompt'))
  --         ctx.keymap('n', 'a', deck.action_mapping('prompt'))
  --         ctx.keymap('n', '@', deck.action_mapping('toggle_select'))
  --         ctx.keymap('n', '*', deck.action_mapping('toggle_select_all'))
  --         ctx.keymap('n', 'p', deck.action_mapping('toggle_preview_mode'))
  --         ctx.keymap('n', 'd', deck.action_mapping('delete'))
  --         ctx.keymap('n', '<CR>', deck.action_mapping('default'))
  --         ctx.keymap('n', 'o', deck.action_mapping('open'))
  --         ctx.keymap('n', 'O', deck.action_mapping('open_keep'))
  --         ctx.keymap('n', 's', deck.action_mapping('open_split'))
  --         ctx.keymap('n', 'v', deck.action_mapping('open_vsplit'))
  --         ctx.keymap('n', 'N', deck.action_mapping('create'))
  --         ctx.keymap('n', 'w', deck.action_mapping('write'))
  --         ctx.keymap('n', '<C-u>', deck.action_mapping('scroll_preview_up'))
  --         ctx.keymap('n', '<C-d>', deck.action_mapping('scroll_preview_down'))

  --         -- If you want to start the filter by default, call ctx.prompt() here
  --         ctx.prompt()
  --       end,
  --     })

  --     --key-mapping for explorer source (requires `require('deck.easy').setup()`).
  --     vim.api.nvim_create_autocmd('User', {
  --       pattern = 'DeckStart:explorer',
  --       callback = function(e)
  --         local ctx = e.data.ctx --[[@as deck.Context]]
  --         ctx.keymap('n', 'h', deck.action_mapping('explorer.collapse'))
  --         ctx.keymap('n', 'l', deck.action_mapping('explorer.expand'))
  --         ctx.keymap('n', '.', deck.action_mapping('explorer.toggle_dotfiles'))
  --         ctx.keymap('n', 'c', deck.action_mapping('explorer.clipboard.save_copy'))
  --         ctx.keymap('n', 'm', deck.action_mapping('explorer.clipboard.save_move'))
  --         ctx.keymap('n', 'p', deck.action_mapping('explorer.clipboard.paste'))
  --         ctx.keymap('n', 'x', deck.action_mapping('explorer.clipboard.paste'))
  --         ctx.keymap('n', '<Leader>ff', deck.action_mapping('explorer.dirs'))
  --         ctx.keymap('n', 'P', deck.action_mapping('toggle_preview_mode'))
  --         ctx.keymap('n', '~', function()
  --           ctx.do_action('explorer.get_api').set_cwd(vim.fs.normalize('~'))
  --         end)
  --         ctx.keymap('n', '\\', function()
  --           ctx.do_action('explorer.get_api').set_cwd(vim.fs.normalize('/'))
  --         end)
  --       end
  --     })
  --   end,
  -- },

  {
    "saghen/blink.cmp",
    build = function()
      -- build the fuzzy matcher, wait up to 60 seconds
      -- you can use `gb` in `:Lazy` to rebuild the plugin as needed
      require('blink.cmp').build():pwait()
    end,
    dependencies = {
      "saghen/blink.lib",
      luasnip_config,
      "niuiic/blink-cmp-rg.nvim",
      "folke/lazydev.nvim",
      "kristijanhusak/vim-dadbod-completion",
      "nvim-tree/nvim-web-devicons",
      "onsails/lspkind.nvim",
    },

    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    config = function()
      local blink_cmp = require("blink-cmp")
      local luasnip = require("luasnip")

      blink_cmp.setup({
        cmdline = {
          keymap = {
            preset = "inherit",
            ["<CR>"] = { "fallback" },
          },
          completion = {
            list = { selection = { preselect = false } },
            menu = { auto_show = true },
          },
        },
        completion = {
          -- ghost_text = { enabled = true },
          list = {
            selection = {
              preselect = false,
            },
          },
          menu = {
            auto_show = function(ctx, items)
              -- only enable menu for sql filetype
              return vim.bo.filetype == 'sql'
            end,
            draw = {
              components = {
                kind_icon = {
                  text = function(ctx)
                    local icon = ctx.kind_icon
                    if vim.tbl_contains({ "Path" }, ctx.source_name) then
                      local dev_icon, _ = require("nvim-web-devicons").get_icon(ctx.label)
                      if dev_icon then
                        icon = dev_icon
                      end
                    else
                      icon = require("lspkind").symbol_map[ctx.kind] or ""
                    end

                    return icon .. ctx.icon_gap
                  end,
                },
              },
            },
          },
          trigger = {
            show_on_trigger_character = false,
            show_on_insert = false,
            show_in_snippet = false,
          },
        },
        keymap = {
          preset = "default",
          ["<C-x><C-n>"] = {
            function(cmp)
              return cmp.show({ providers = { "lsp" } })
            end,
          },
          ["<C-x><C-b>"] = {
            function(cmp)
              return cmp.show({ providers = { "buffer" } })
            end,
          },
          ["<C-x><C-p>"] = {
            function(cmp)
              return cmp.show({ providers = { "path" } })
            end,
          },
          ["<Tab>"] = {
            function(cmp)
              if cmp.is_visible() then
                return cmp.select_next()
              elseif luasnip.expand_or_locally_jumpable() then
                return luasnip.expand_or_jump()
              elseif cmp.snippet_active() then
                return cmp.accept()
              else
                return cmp.select_and_accept()
              end
            end,
            -- 'snippet_forward',
            "fallback",
          },
          ["<S-Tab>"] = {
            function(cmp)
              if cmp.is_visible() then
                return cmp.select_prev()
              elseif luasnip.jumpable(-1) then
                return luasnip.jump(-1)
              else
                return cmp.fallback()
              end
            end,
          },
          ["<CR>"] = {
            "accept",
            "fallback",
          },
        },
        signature = { enabled = true },
        snippets = {
          preset = "luasnip",
        },
        sources = {
          default = {
            "lsp",
            "path",
            "snippets",
            "buffer",
            "ripgrep",
          },
          per_filetype = {
            sql = { "snippets", "dadbod", "buffer" },
            lua = { inherit_defaults = true, "lazydev" },
          },
          providers = {
            ripgrep = {
              module = "blink-cmp-rg",
              name = "Ripgrep",
            },
            lazydev = {
              name = "LazyDev",
              module = "lazydev.integrations.blink",
              score_offset = 100,
            },
            dadbod = {
              name = "Dadbod",
              module = "vim_dadbod_completion.blink",
            },
          },
        },
      })
    end,
  },
}
