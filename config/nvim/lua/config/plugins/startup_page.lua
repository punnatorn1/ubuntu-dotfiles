return {
  "goolord/alpha-nvim",
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    -- 1. Pure ASCII art
    local ascii_art = { "Pannathorn is God" }

    dashboard.section.header.val = ascii_art

    dashboard.section.header.opts = {
      position = "center",
      hl = "Type",
    }

    -- Completely override the layout to remove buttons and footer
    dashboard.config.layout = {
      { type = "padding", val = 4 }, -- Adds some space at the top
      dashboard.section.header,      -- Draws your ASCII
    }

    alpha.setup(dashboard.opts)

    -- 2. DISARM THE ENTER KEY
    -- This stops Alpha from trying to click non-existent buttons and crashing
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "alpha",
      callback = function()
        vim.keymap.set("n", "<CR>", "<Nop>", { buffer = true })
      end,
    })
  end
}
