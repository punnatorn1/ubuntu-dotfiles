return {
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main", -- must match nvim-treesitter's main branch
    config = function()
      require("nvim-treesitter-textobjects").setup { select = { lookahead = true } }
      local select = require("nvim-treesitter-textobjects.select")
      for keys, obj in pairs({ af = "@function.outer", ["if"] = "@function.inner", ac = "@class.outer", ic = "@class.inner" }) do
        vim.keymap.set({ "x", "o" }, keys, function() select.select_textobject(obj, "textobjects") end)
      end
    end,
  },
}
