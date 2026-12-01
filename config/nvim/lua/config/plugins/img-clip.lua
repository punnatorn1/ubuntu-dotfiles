return {
  "HakonHarnes/img-clip.nvim",
  event = "VeryLazy",
  opts = {
    default = {
      file_name = "%Y-%m-%d-%H-%M-%S",
      relative_template_path = true,
      prompt_for_file_name = false,
      insert_mode_after_paste = false,
    }
  },
  keys = {
    -- suggested keymap
    { "<leader>pi", "<cmd>PasteImage<cr>", desc = "Paste image from system clipboard" },
  },
}
