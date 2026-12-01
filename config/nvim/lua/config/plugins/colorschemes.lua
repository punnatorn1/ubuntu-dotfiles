return {
  { "navarasu/onedark.nvim" },
  { "rktjmp/lush.nvim" },
  { "Scysta/pink-panic.nvim" },
  { "aktersnurra/no-clown-fiesta.nvim" },
  { "EdenEast/nightfox.nvim" },
  { "folke/tokyonight.nvim",                      config = function() vim.cmd.colorscheme "tokyonight" end },
  { "https://codeberg.org/evergarden/nvim.git",   config = function() vim.cmd.colorscheme "evergarden" end },
  { "https://github.com/neanias/everforest-nvim", config = function() vim.cmd.colorscheme "everforest" end },
  {
    "https://github.com/sainnhe/gruvbox-material",
    config = function()
      vim.o.background = "dark"
      vim.cmd.colorscheme "gruvbox-material"
    end
  },
  { "https://github.com/sainnhe/sonokai", config = function() vim.cmd.colorscheme "sonokai" end },
  { 'olivercederborg/poimandres.nvim', },
  {
    "jpwol/thorn.nvim",
    lazy = false,
    priority = 1000,
    opts = {}
  },
  { "https://codeberg.org/jthvai/lavender.nvim", },
  { "https://github.com/Rigellute/shades-of-purple.vim", },
  -- dark-only theme; its Telescope highlights load automatically
  { "ficd0/ashen.nvim",                                  version = "*", lazy = false, priority = 1000, opts = {} },
}
