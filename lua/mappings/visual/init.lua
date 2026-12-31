local dial_map = require("dial.map")

local visual = {
  {
    "g<C-a>",
    function()
      dial_map.manipulate("increment", "gvisual")
    end,
    desc = "Increment with dial",
  },
  {
    "g<C-x>",
    function()
      dial_map.manipulate("decrement", "gvisual")
    end,
    desc = "Decrement with dial",
  },

  {
    "<C-a>",
    function()
      dial_map.manipulate("increment", "visual")
    end,
    desc = "Increment with dial",
  },
  {
    "<C-x>",
    function()
      dial_map.manipulate("decrement", "visual")
    end,
    desc = "Decrement with dial",
  },

  { "<C-k>", [[:<C-U>exec "'<,'>move '<-" . (1+v:count1)<cr>gv]], desc = "Move line up" },
  { "<C-j>", [[:<C-U>exec "'<,'>move '>+" . (0+v:count1)<cr>gv]], desc = "Move line down" },

  -- Visual only: in select mode these would hijack typing over snippet placeholders
  { "<S-h>", "DVB_Drag('left')", desc = "Drag left", mode = "x", expr = true, remap = true },
  { "<S-l>", "DVB_Drag('right')", desc = "Drag right", mode = "x", expr = true, remap = true },
  { "<S-j>", "DVB_Drag('down')", desc = "Drag down", mode = "x", expr = true, remap = true },
  { "<S-k>", "DVB_Drag('up')", desc = "Drag up", mode = "x", expr = true, remap = true },
}

return visual
