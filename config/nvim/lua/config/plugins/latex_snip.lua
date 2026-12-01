return {
  "iurimateus/luasnip-latex-snippets.nvim",
  -- vimtex isn't required if using treesitter
  dependencies = { "L3MON4D3/LuaSnip", "lervag/vimtex" },
  config = function()
    -- tex only: in markdown notes `mk` fired inside words like mkdir
    require("luasnip-latex-snippets").setup({ allow_on_markdown = false })
    -- or setup({ use_treesitter = true })
    -- (autosnippets are turned on in luasnip.lua; calling luasnip's setup here again reset its options)
  end,
}
