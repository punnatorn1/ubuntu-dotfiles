return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    -- bigfile = { enabled = true },
    -- dashboard = { enabled = true },
    explorer = { enabled = true },
    picker = { sources = { explorer = { hidden = true } } },
    -- indent = { enabled = true },
    -- input = { enabled = true },
    -- picker = { enabled = true },
    -- notifier = { enabled = true },
    -- quickfile = { enabled = true },
    -- scope = { enabled = true },
    -- scroll = { enabled = true },
    -- statuscolumn = { enabled = true },
    -- words = { enabled = true },
    zen = { enabled = true }
  },
  keys = {
    { "<leader>ee", function() Snacks.explorer() end, desc = "File Explorer" },
    { "<leader>uz", function() Snacks.zen.zoom() end, desc = "Toggle Zoom" },
  }
}
