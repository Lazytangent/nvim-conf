---@param path string
local function org_files(path)
  local org_directory = "~/.local/src/org"
  return ("%s/%s"):format(org_directory, path)
end

return {
  {
    "nvim-orgmode/orgmode",
    opts = {
      org_adapt_indentation = false,
      -- org_startup_indented = true,
      org_agenda_files = {
        "~/Documents/org/*",
        org_files("daily/*"),
        org_files("work/tickets/index.org"),
        org_files("tasks/repeated.org"),
        org_files("tasks/todo.org"),
      },
      org_agenda_skip_deadline_if_done = true,
      org_agenda_skip_scheduled_if_done = true,
      org_agenda_span = 10,
      org_agenda_start_day = "+0d",
      org_default_notes_file = "~/.local/src/org/default.org",
      org_hide_emphasis_markers = true,
      org_highlight_latex_and_related = "entities",
      org_src_window_setup = "botright new",
      org_startup_folded = "showeverything",
      org_todo_keywords = {
        "TODO(t)",
        "PROJ(p)",
        "IN-PROGRESS(i)",
        "|",
        "DONE(d)",
      },
      org_todo_keyword_faces = {
        ["IN-PROGRESS"] = ":foreground blue :background #fefefe :weight bold",
        PROJ = ":background #FFFFFF :slant italic :underline on",
        DONE = ":foreground #00ff00",
      },
      emacs_config = {
        config_path = "$HOME/.config/emacs/init.el",
      },
      mappings = {
        org = {
          org_todo = { "cit", "<localleader>mtt" },
          org_todo_prev = { "cit", "<localleader>mtd" },
          org_meta_return = { "<leader><cr>", "<C-CR>" },
          -- I prefer the normal Vim mappings for navigating up and down the document.
          -- org_backward_heading_same_level = false,
          -- org_forward_heading_same_level = false,
          org_previous_visible_heading = false,
          org_next_visible_heading = false,
        },
      },
      win_split_mode = "40split",
    },
  },
  {
    "chipsenkbeil/org-roam.nvim",
    opts = {
      directory = "~/.local/src/org/",
      extensions = {
        dailies = {
          bindings = {
            goto_today = "<localleader>nd.",
          },
          templates = {
            d = {
              description = "Default",
              template = "%?",
              target = "%<%Y-%m-%d>.org",
            },
            w = {
              description = "Work Days",
              template = {
                "* Work Items :work:",
                "** Tickets :tickets:",
                "- %?",
                "** Meetings :meetings:",
                "** Tangential Stuff",
                "** Stand-up",
                "** PR Reviews",
                "** Documentation Reviews",
                "** PD/NR Alerts :pd:nr:",
                "* Non-Work Items",
              },
              target = "%<%Y-%m-%d>.org",
            },
            n = {
              description = "Non-work days",
              template = "%?",
              target = "%<%Y-%m-%d>.org",
            },
          },
        },
      },
      templates = {
        -- Templates already come with the headline based on the title
        d = {
          description = "Default",
          template = "%?",
          target = "%<%Y%m%d%H%M%S>-%[slug].org",
        },
        c = {
          description = "Comp-sci",
          template = "%?",
          target = "comp-sci/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        i = {
          description = "item",
          template = "%?",
          target = "items/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        -- Keep templates at the top level with single-character keys: org-roam only
        -- adds the ID and title to top-level templates. `q` is the menu's quit key.

        -- Browsers
        a = {
          description = "Browser: Arc",
          template = "%?",
          target = "browsers/arc/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        b = {
          description = "Browser: Qutebrowser",
          template = "%?",
          target = "browsers/qutebrowser/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        f = {
          description = "Browser: Firefox",
          template = "%?",
          target = "browsers/firefox/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        l = {
          description = "Browser: Lynx",
          template = "%?",
          target = "browsers/lynx/%<%Y%m%d%H%M%S>-%[slug].org",
        },

        -- Work
        w = {
          description = "Work: General",
          template = "%?",
          target = "work/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        m = {
          description = "Work: Meetings",
          template = "%?",
          target = "work/meetings/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        o = {
          description = "Work: Off-Topic",
          template = "%?",
          target = "work/off-topic/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        p = {
          description = "Work: PR Reviews",
          template = "%?",
          target = "work/pr-reviews/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        t = {
          description = "Work: Tickets",
          template = "%?",
          target = "work/tickets/%[slug].org",
        },

        -- Languages
        r = {
          description = "Language: Rust",
          template = "%?",
          target = "languages/rust/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        u = {
          description = "Language: Lua",
          template = "%?",
          target = "languages/lua/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        x = {
          description = "Language: TeX",
          template = "%?",
          target = "languages/tex/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        y = {
          description = "Language: Python",
          template = "%?",
          target = "languages/python/%<%Y%m%d%H%M%S>-%[slug].org",
        },
        z = {
          description = "Language: Zig",
          template = "%?",
          target = "languages/zig/%<%Y%m%d%H%M%S>-%[slug].org",
        },
      },
    },
    cmd = {
      "RoamUpdate",
      "RoamSave",
      "RoamToday",
    },
    keys = {
      "<leader>n",
    },
  },
}
