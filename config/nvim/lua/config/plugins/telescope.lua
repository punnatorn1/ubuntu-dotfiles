return {
  {
    'nvim-telescope/telescope.nvim',
    version = '*',
    dependencies = {
      'nvim-lua/plenary.nvim',
      -- optional but recommended
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    config = function()
      require('telescope').setup {
        defaults = {
          results_title = "    A Trifling Victory, But a Victory Nonetheless․    ",
          prompt_prefix = " 󰱯 ",
          selection_caret = " 󰱱 ",
        },
        pickers = {
          find_files = {
            hidden = true,
            theme = "ivy"
          }
        },
        extensions = {
          fzf = {}
        }
      }

      require('telescope').load_extension('fzf')

      local cool_quotes = {
        "      More Arrive Foolishly Seeking Fortune And Glory In This Domain Of The Damned      ",
        "󱉏 󱉏    Glittering gold, trinkets and baubles... Paid for in blood    󱉏 󱉏 ",
        "󰱯 󰱯 󰱯 󰱯  There Can Be No Bravery Without Madness 󰱯 󰱯 󰱯 󰱯 ",
        "     Slowly, Gently, This Is How a Life is Taken     ",
        "  󰜸 󰜸  Remind Yourself That Overconfidence is a Slow and Insidious Killer 󰜸 󰜸   ",
        "     Many Fall In The Face of Chaos, But Not This One, Not Today     ",
        "     And Now The True Test... Hold Fast, Or Expire     ",
        "     The Leaves Fall, Never To Grow Again     ",
        "    Another Life Wasted in the Pursuit of Glory And Gold    ",
      }

      vim.keymap.set("n", "<space>fh", require('telescope.builtin').help_tags)
      vim.keymap.set('n', '<leader>fg', require('telescope.builtin').live_grep, { desc = 'Telescope live grep' })
      vim.keymap.set('n', '<leader>fc', require('telescope.builtin').grep_string, { desc = 'Grep word under cursor' })
      vim.keymap.set("n", "<space>fd", function()
        math.randomseed(os.time())
        local random_title = cool_quotes[math.random(#cool_quotes)]
        require('telescope.builtin').find_files({
          prompt_title = random_title,
        })
      end)
      vim.keymap.set("n", "<space>ct", function()
        require('telescope.builtin').colorscheme {
          enable_preview = true,
          ignore_builtins = true
        }
      end)
      vim.keymap.set("n", "<space>en", function()
        require('telescope.builtin').find_files {
          cwd = vim.fn.stdpath("config")
        }
      end)
      vim.keymap.set("n", "<space>ep", function()
        require('telescope.builtin').find_files {
          cwd = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy")
        }
      end)

      require "config.telescope.multigrep".setup()
    end
  }
}
