return {
  {
    'saghen/blink.cmp',
    -- optional: provides snippets for the snippet source
    dependencies = { 'rafamadriz/friendly-snippets', 'L3MON4D3/LuaSnip' },

    -- use a release tag to download pre-built binaries
    version = '1.*',

    opts = {
      snippets = { preset = "luasnip" },
      completion = {
        menu = {
          -- no popup inside LaTeX math, so Tab jumps between snippet fields
          auto_show = function()
            return not (vim.bo.filetype == "tex" and vim.fn["vimtex#syntax#in_mathzone"]() == 1)
          end,
        },
      },
      keymap = {
        preset = 'default',
        ['<Tab>'] = {
          function(cmp)
            local ls = require("luasnip")
            if ls.expandable() then
              -- 1. Cancel blink's background task to unlock the buffer
              cmp.cancel()

              -- 2. Schedule LuaSnip to expand safely on the very next tick
              vim.schedule(function()
                ls.expand()
              end)

              return true -- Tell blink we handled the keystroke
            end
          end,

          'accept',
          'snippet_forward',
          -- blink's 'fallback' doesn't pass Tab through on this setup, so send it ourselves
          function()
            vim.api.nvim_feedkeys(vim.keycode('<Tab>'), 'n', false)
            return true
          end,
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer", "jupynium" },
        providers = {
          lsp = {
            -- pyright bug: typing a keyword (as, is, in...) inside `from x import ...`
            -- offers an auto-import item that adds the name to the line a second time
            transform_items = function(ctx, items)
              if not ctx.line:match('^%s*from%s.+%simport%s') then return items end
              return vim.tbl_filter(function(item) return item.detail ~= 'Auto-import' end, items)
            end,
          },
          jupynium = {
            name = "Jupynium",
            module = "jupynium.blink_cmp",
            score_offset = 100,
          }
        },
      },
      appearance = {
        nerd_font_variant = 'mono' },

      signature = { enabled = true }
    },
  }
}
