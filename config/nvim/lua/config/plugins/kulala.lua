-- HTTP client: write requests in .http files, send with <leader>Rs
return {
  {
    "dont-be-evil-company/kulala.nvim",
    -- v6+ needs a closed-source kulala-core binary and a license token; v5.3.4 is the last plain-curl release.
    tag = "v5.3.4",
    -- fmt submodule is the separate kulala-fmt tool, unused by the plugin; cloning it broke checkout.
    submodules = false,
    ft = { "http", "rest" },
    keys = {
      { "<leader>Rs", desc = "Send request" },
      { "<leader>Ra", desc = "Send all requests" },
      { "<leader>Rb", desc = "Open scratchpad" },
    },
    opts = {
      global_keymaps = true,
      global_keymaps_prefix = "<leader>R",
      kulala_keymaps_prefix = "",
    },
  },
}
