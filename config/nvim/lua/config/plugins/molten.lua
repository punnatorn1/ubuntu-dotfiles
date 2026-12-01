return {
  {
    "benlubas/molten-nvim",
    version = "^1.0.0", -- use version <2.0.0 to avoid breaking changes
    dependencies = { "3rd/image.nvim" },
    build = ":UpdateRemotePlugins",
    init = function()
      -- 1. Enable inline virtual text output
      vim.g.molten_virt_text_output = true

      -- 2. Places the virtual text output directly below the cell/line
      vim.g.molten_virt_lines_off_by_1 = false

      -- 3. Prevent the floating window from automatically popping up on evaluation
      vim.g.molten_auto_open_output = false

      -- 4. Optional: Wrap text for virtual text outputs so lines aren't cut off
      vim.g.molten_wrap_output = true

      -- these are examples, not defaults. Please see the readme
      vim.g.molten_image_provider = "image.nvim"
      vim.g.molten_output_win_max_height = 20

      -- Initialize plugin
      vim.keymap.set("n", "<leader>mi", ":MoltenInit<CR>",
        { silent = true, desc = "Initialize the plugin" })

      -- Execute cell
      vim.keymap.set("n", "<leader>mo", ":MoltenEvaluateOperator<CR>",
        { silent = true, desc = "run operator selection" })
      vim.keymap.set("n", "<leader>ml", ":MoltenEvaluateLine<CR>",
        { silent = true, desc = "evaluate line" })
      vim.keymap.set("n", "<leader>mr", ":MoltenReevaluateCell<CR>",
        { silent = true, desc = "re-evaluate cell" })
      vim.keymap.set("v", "<leader>mv", ":<C-u>MoltenEvaluateVisual<CR>gv",
        { silent = true, desc = "evaluate visual selection" })

      -- Image pop up
      vim.keymap.set("n", "<leader>mp", ":<C-u>MoltenImagePopup<CR>",
        { silent = true, desc = "Pop image into new window" })

      -- The Output Window Controls
      -- 1. Show AND Enter Output (Guarantees it is open before entering)
      vim.keymap.set("n", "<leader>me", function()
        vim.cmd("MoltenShowOutput")
        vim.cmd("noautocmd MoltenEnterOutput")
      end, { desc = "Show and Enter Output" })

      -- 2. Toggle Output Window
      local molten_is_hidden = false
      vim.keymap.set("n", "<leader>mt", function()
        if molten_is_hidden then
          vim.cmd("MoltenShowOutput")
          molten_is_hidden = false
        else
          vim.cmd("MoltenHideOutput")
          molten_is_hidden = true
        end
      end, { desc = "Toggle Molten Output" })
    end,

  },
  {
    "GCBallesteros/NotebookNavigator.nvim",
    dependencies = {
      "echasnovski/mini.comment",
      "benlubas/molten-nvim",
    },
    keys = {
      {
        "]c",
        function()
          require("notebook-navigator").move_cell("d")
          -- If we landed on the marker, move down (j) and to the first character (^)
          if string.find(vim.api.nvim_get_current_line(), "# %%", 1, true) then
            vim.cmd("normal! j^")
          end
        end,
        desc = "Next Cell"
      },
      {
        "[c",
        function()
          -- 1. Search backwards to find the marker for the cell we are currently in.
          -- (The 'c' flag means if we are ALREADY on the marker, stay there).
          vim.fn.search("# %%", "bcW")

          -- 2. Move beyond it to find the PREVIOUS cell's marker.
          vim.fn.search("# %%", "bW")

          -- 3. Drop down one line into the code.
          if string.find(vim.api.nvim_get_current_line(), "# %%", 1, true) then
            vim.cmd("normal! j^")
          end
        end,
        desc = "Previous Cell"
      },
      {
        "<leader>rc",
        function()
          require("notebook-navigator").run_cell()
        end,
        desc = "Run Cell"
      },
      {
        "<leader>rx",
        function()
          require("notebook-navigator").run_and_move()
          if string.find(vim.api.nvim_get_current_line(), "# %%", 1, true) then
            vim.cmd("normal! j^")
          end
        end,
        desc = "Run Cell & Move Next"
      },
      {
        "<leader>ra",
        function()
          local nn = require("notebook-navigator")

          -- Define a recursive function instead of a blocking while loop
          local function run_and_continue()
            -- 1. Run the current cell
            nn.run_cell()

            -- 2. Search forward for the next cell marker
            local next_marker = vim.fn.search("# %%", "W")

            -- 3. Break conditions: No more markers, or marker is at the very EOF
            if next_marker == 0 or next_marker == vim.fn.line('$') then
              return
            end

            -- 4. Drop the cursor down one line into the code
            if string.find(vim.api.nvim_get_current_line(), "# %%", 1, true) then
              vim.cmd("normal! j^")
            end

            -- 5. Wait 50 milliseconds before triggering the next run.
            -- This gives Molten's RPC backend and Neovim's UI time to sync!
            vim.defer_fn(run_and_continue, 50)
          end

          -- Kick off the first execution
          run_and_continue()
        end,
        desc = "Notebook: Run All Below"
      },
      {
        "<leader>ra",
        function()
          local nn = require("notebook-navigator")

          while true do
            -- 1. Run the current cell.
            -- (Using run_cell instead of run_and_move guarantees no markers are inserted)
            nn.run_cell()

            -- 2. Search forward for the next cell marker.
            -- ('W' means don't wrap back to the top of the file)
            local next_marker = vim.fn.search("# %%", "W")

            -- 3. If it returns 0, no more markers exist below us. The loop is finished!
            if next_marker == 0 then
              break
            end

            -- 4. Safeguard: If the final marker is literally the last line of the file,
            -- we break here so we don't try to run an empty "ghost" cell.
            if next_marker == vim.fn.line('$') then
              break
            end

            -- 5. Drop the cursor down one line into the code for the next iteration
            if string.find(vim.api.nvim_get_current_line(), "# %%", 1, true) then
              vim.cmd("normal! j^")
            end
          end
        end,
        desc = "Notebook: Run All Below"
      },
    },
    config = function()
      require("notebook-navigator").setup({
        cell_markers = {
          python = "# %%",
        },
        repl_provider = "molten",
      })
    end,
  }
}
