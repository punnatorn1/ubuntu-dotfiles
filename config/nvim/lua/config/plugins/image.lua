return {
  "3rd/image.nvim",
  opts = {
    backend = "kitty",
    processor = "magick_cli",
    tmux_show_only_in_active_window = true,
    integrations = {
      markdown = {
        enabled = true,
        clear_in_insert_mode = false,
        download_remote_images = false,
        only_render_image_at_cursor = false,
        filetypes = { "markdown", "vimwiki", "obsidian" },

        resolve_image_path = function(document_path, image_path, fallback)
          -- Ask obsidian.nvim for the active workspace (vault)
          local ok, obsidian = pcall(require, "obsidian")
          if ok then
            local client = obsidian.get_client()
            if client and Obsidian.dir then
              local vault_root = tostring(Obsidian.dir)

              -- Check Attachments folder first, then vault root
              local paths_to_check = {
                vault_root .. "/attachments/" .. image_path,
                vault_root .. "/" .. image_path,
              }

              for _, path in ipairs(paths_to_check) do
                if vim.fn.filereadable(path) == 1 then
                  return path
                end
              end
            end
          end

          return fallback(document_path, image_path)
        end
      },
    },
    max_width = 100,
    max_height = 12,
    max_width_window_percentage = math.huge,
    max_height_window_percentage = math.huge,
    window_overlap_clear_enabled = true,
    window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
  },
}
