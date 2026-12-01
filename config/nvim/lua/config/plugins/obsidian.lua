return {
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*", -- use latest release, remove to use latest commit
    ---@module 'obsidian'
    ---@type obsidian.config
    opts = {
      legacy_commands = false, -- this will be removed in 4.0.0
      workspaces = {
        {
          name = "Emperor",
          path = "/home/pannathorn/Documents/ObsidianVault/Emperor"
        },
        {
          name = "Sovereign",
          path = "/home/pannathorn/Documents/ObsidianVault/Sovereign"
        },
      },
      note_id_func = function(title)
        return title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
      end
    },
  },

  vim.keymap.set("n", "<space>ow", "<cmd>Obsidian workspace<CR>"),
  vim.keymap.set("n", "<space>oq", "<cmd>Obsidian quick_switch<CR>"),
  vim.keymap.set("n", "<space>on", "<cmd>Obsidian new<CR>"),
  vim.keymap.set("n", "<space>oi", "<cmd>Obsidian paste_img<CR>"),
}
