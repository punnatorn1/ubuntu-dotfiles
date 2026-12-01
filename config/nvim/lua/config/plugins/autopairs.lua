return {
  {
    'windwp/nvim-autopairs',
    event = "InsertEnter",
    config = function()
      local npairs = require("nvim-autopairs")
      npairs.setup({})
      -- in .tex, the lr( lr[ lr{ snippets add their own \right), so don't pair right after `lr`
      local not_lr = require("nvim-autopairs.conds").not_before_regex("lr", 2)
      for _, ch in ipairs({ "(", "[", "{" }) do
        for _, rule in ipairs(npairs.get_rules(ch)) do
          rule:with_pair(function(opts) if vim.bo.filetype == "tex" then return not_lr(opts) end end)
        end
      end
    end,
  }
}
