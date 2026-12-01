local venv = vim.fn.expand("~/.virtualenvs/jupynium/bin/")

return {
  {
    "kiyoon/jupynium.nvim",
    build = "uv pip install . notebook nbclassic --python=$HOME/.virtualenvs/jupynium/bin/python",
    opts = {
      python_host = venv .. "python",
      jupyter_command = venv .. "jupyter",
      -- Dedicated Firefox profile whose userChrome.css hides the tab and address bars
      firefox_profiles_ini_path = "~/snap/firefox/common/jupynium/profiles.ini",
    },
    config = function(_, opts)
      -- Snap Firefox needs the snap geckodriver; /usr/local/bin/geckodriver is a broken Ruby gem wrapper
      vim.env.SE_GECKODRIVER = "/snap/bin/geckodriver"
      require("jupynium").setup(opts)
    end,
  },
  "rcarriga/nvim-notify",   -- optional
  -- optional, UI for :JupyniumKernelSelect; input popup off so LSP rename stays in the cmdline
  { "stevearc/dressing.nvim", opts = { input = { enabled = false } } },
}
