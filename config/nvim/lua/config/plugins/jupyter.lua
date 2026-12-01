-- return {
--   "ajbucci/ipynb.nvim",
--   lazy = false,
--   dependencies = {
--     "nvim-treesitter/nvim-treesitter",
--     "neovim/nvim-lspconfig",
--     -- "nvim-tree/nvim-web-devicons", -- optional, for language icons
--     -- "folke/snacks.nvim", -- optional, for inline images
--   },
--   opts = {
--     keymaps = {
--       execute_all_below = "<leader>kA",
--     }
--   },
--   keys = {
--     {
--       "<leader>kd",
--       "<cmd>NotebookDeleteCell<cr>",
--       desc = "Notebook: Execute All"
--     }
--   },
-- }

return {
  "ajbucci/ipynb.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "neovim/nvim-lspconfig",
    -- "nvim-tree/nvim-web-devicons", -- optional, for language icons
    -- "folke/snacks.nvim", -- optional, for inline images
  },
  -- The cell editor draws its own line numbers. By default it shows the notebook's numbers behind it, but Neovim
  -- pushes the editor up when a cell is taller than the window, so those numbers stop lining up with the text.
  opts = { float = { show_line_numbers = true } },
  config = function(_, opts)
    require("ipynb").setup(opts)
    -- nvim-tree creates 0-byte files; treat them as new notebooks instead of failing the JSON parse
    local nb_io = require("ipynb.io")
    local read = nb_io.read_ipynb
    nb_io.read_ipynb = function(path)
      if vim.fn.getfsize(path) == 0 then return nb_io.create_empty_notebook() end
      return read(path)
    end

    -- shortcut: ipynb.nvim sizes the <leader>ko output float by line count, so one long wrapped line gets cut off;
    -- remove once fixed upstream
    local output = require("ipynb.output")
    local open_float = output.open_output_float
    output.open_output_float = function(...)
      open_float(...)
      if vim.bo.filetype ~= "notebook_output" then return end
      local win, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
      vim.wo[win].smoothscroll = true -- scroll inside one long line, not past it
      -- j/k move by screen row, so they scroll down and up through a wrapped line
      vim.keymap.set("n", "j", "gj", { buffer = buf })
      vim.keymap.set("n", "k", "gk", { buffer = buf })
      local cfg = vim.api.nvim_win_get_config(win)
      cfg.height = math.min(vim.api.nvim_win_text_height(win, {}).all, math.floor(vim.o.lines * 0.7))
      cfg.row = math.floor((vim.o.lines - cfg.height) / 2)
      vim.api.nvim_win_set_config(win, cfg)
    end

    -- Cell-mode K: nvim 0.13 hover drops results because ipynb.nvim tags them with the notebook buffer, not the cell buffer.
    -- shortcut: workaround for a plugin bug, remove once ipynb.nvim fixes it upstream
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(ev)
        if not vim.api.nvim_buf_get_name(ev.buf):match("%.ipynb:.+%]$") then return end
        vim.schedule(function() -- run after the K mapping in core/keymaps.lua
          vim.keymap.set("n", "K", function()
            local params = vim.lsp.util.make_position_params(0, "utf-16")
            vim.lsp.buf_request_all(0, "textDocument/hover", params, function(results)
              for _, res in pairs(results) do
                local contents = res.result and res.result.contents
                if contents then
                  local lines = vim.lsp.util.convert_input_to_markdown_lines(contents)
                  if #lines > 0 then
                    return vim.lsp.util.open_floating_preview(lines, "markdown", {
                      focus_id = "textDocument/hover",
                      relative = "editor", -- cell editor is a small float; size against the whole screen
                      max_width = math.floor(vim.o.columns * 0.8),
                      max_height = math.floor(vim.o.lines * 0.7),
                    })
                  end
                end
              end
            end)
          end, { buffer = ev.buf, desc = "LSP hover (notebook cell)" })

          -- shortcut: nvim 0.13 gd jumps with :cfirst, which ipynb.nvim doesn't catch, so the notebook view opens inside the
          -- cell editor. Jump with show_document, which the plugin handles (closes the editor first). Remove once fixed upstream.
          vim.keymap.set("n", "gd", function()
            vim.lsp.buf.definition({
              on_list = function(what)
                vim.fn.setqflist({}, " ", what)
                vim.lsp.util.show_document(what.items[1].user_data, "utf-16", { focus = true })
              end,
            })
          end, { buffer = ev.buf, desc = "LSP definition (notebook cell)" })
        end)
      end,
    })

    -- shortcut: ipynb.nvim makes the cell editor as tall as the cell; if the cell runs off the top or bottom of the
    -- screen, the editor covers the frames. Scroll the cell into view first. Remove once fixed upstream.
    -- Cells taller than the window still cover their top frame: that needs the plugin to cap the editor height.
    local edit, cells = require("ipynb.edit"), require("ipynb.cells")
    local open = edit.open
    local wire_count = 0

    -- shortcut: ipynb.nvim snaps the cell editor back to the cell's first line on every edit. When the cell starts above
    -- the screen, keep the editor's scroll and fit it to the window instead, so the view doesn't jump. Remove once fixed
    -- upstream. Reaches the plugin's private refresh function through debug; does nothing if the plugin renames it.
    local refresh, refresh_i
    for i = 1, math.huge do
      local n, v = debug.getupvalue(open, i)
      if n == nil or n == "refresh_edit_window" then refresh, refresh_i = v, i break end
    end
    if refresh then
      debug.setupvalue(open, refresh_i, function(state)
        local es = state.edit_state
        local top = es and vim.api.nvim_win_is_valid(es.win) and vim.fn.line("w0", es.win)
        refresh(state)
        es = state.edit_state -- refresh closes the editor if its window is gone
        if not top or not es or es.start_line + 1 >= vim.fn.line("w0", es.parent_win) then return end
        -- the editor sits at the window top: cover only the rest of the cell, at most one window
        local rows = vim.api.nvim_win_text_height(es.win, { start_row = top - 1 }).all
        vim.api.nvim_win_set_height(es.win, math.min(rows, vim.api.nvim_win_get_height(es.parent_win)))
        vim.api.nvim_win_call(es.win, function() vim.fn.winrestview({ topline = top }) end)
      end)
    end

    edit.open = function(state, ...)
      local s, e = cells.get_cell_range(state, (cells.get_cell_at_line(state, vim.fn.line(".") - 1)))
      local w0 = vim.fn.line("w0")
      -- a cell taller than the window whose first line is already above the screen: don't scroll, the editor follows
      -- the notebook's view instead
      local tall = s and w0 > s + 2
        and vim.api.nvim_win_text_height(0, { start_row = s, end_row = e }).all > vim.api.nvim_win_get_height(0)
      if s and not tall and (w0 > s + 1 or vim.fn.line("w$") <= e) then
        vim.fn.winrestview({ topline = s + 1 })
      end
      -- The editor copies this window's sign column. With "auto" the notebook always has one (cell bars) but the
      -- editor usually doesn't, so its text would sit 2 columns left of the notebook text.
      vim.wo.signcolumn = "yes"

      -- shortcut: ipynb.nvim wires a cell editor (Esc, copying typed lines to the notebook) only when it first creates
      -- it, then reuses it after the notebook is reopened (:e) still wired to the old notebook: Esc does nothing and
      -- new lines never reach the notebook (frame breaks, edits not saved). Make it rewire. Remove once fixed upstream.
      if not state.wire_id then
        wire_count = wire_count + 1
        state.wire_id = wire_count
      end
      local src = vim.fn.fnamemodify(state.source_path or "", ":p")
      for _, b in ipairs(vim.api.nvim_list_bufs()) do
        local v = vim.b[b]
        if v.ipynb_edit_source_path == src and v.ipynb_wire_id and v.ipynb_wire_id ~= state.wire_id then
          v.notebook_sync_attached, v.notebook_keymaps_set, v.notebook_lsp_attach_fired = nil, nil, nil
        end
      end
      local ret = open(state, ...)
      if state.edit_state then
        local buf = state.edit_state.buf
        if tall and refresh then -- show the lines the notebook showed
          local es = state.edit_state
          vim.api.nvim_win_call(es.win, function() vim.fn.winrestview({ topline = w0 - es.start_line }) end)
        end
        vim.b[buf].ipynb_wire_id = state.wire_id
        -- shortcut: the cell editor is exactly as tall as the cell, so Ctrl+D/U only move half the cell (2 rows in a
        -- 5-line cell). Leave the cell and scroll the notebook instead. Remove once the plugin handles it.
        for _, key in ipairs({ "<C-d>", "<C-u>" }) do
          vim.keymap.set("n", key, function()
            edit.close(state)
            vim.cmd("normal! " .. vim.keycode(key))
          end, { buffer = buf, desc = "Leave cell and scroll notebook" })
        end
      end
      return ret
    end

    -- shortcut: ipynb.nvim marks the notebook view and cell editors as LSP-attached (for keymaps), so `:lsp restart`
    -- attaches them for real and pyright/ruff check each cell alone ("undefined name" for imports from other cells).
    -- Only the hidden shadow copy should be attached. Remove once fixed upstream.
    local attach = vim.lsp.buf_attach_client
    ---@diagnostic disable-next-line: duplicate-set-field
    vim.lsp.buf_attach_client = function(bufnr, client_id)
      local b = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr
      if vim.api.nvim_buf_is_valid(b) and (vim.b[b].ipynb_is_edit_buffer or vim.bo[b].filetype == "ipynb") then
        return false
      end
      return attach(bufnr, client_id)
    end

    -- shortcut: ipynb.nvim leaves the cell editor open when focus moves to the notebook window (Ctrl+h/l, <C-w>w,
    -- mouse), so typing lands in the notebook view. Close the editor like <Esc> does. Remove once fixed upstream.
    vim.api.nvim_create_autocmd("WinEnter", {
      callback = function()
        vim.schedule(function()
          local st = require("ipynb.state").get(vim.api.nvim_get_current_buf())
          local e = st and st.edit_state
          if e and vim.api.nvim_get_current_win() == e.parent_win then
            edit.close(st)
          end
        end)
      end,
    })

    -- shortcut: ipynb.nvim shifts completion requests from the cell editor to notebook lines but doesn't shift the
    -- reply back, so items with their own position (dict keys, π icon) land on the wrong line. Remove once fixed upstream.
    require("ipynb.lsp.request").register_interceptor("textDocument/completion", function(ctx, method, params, handler, client)
      if not ctx.is_edit_buf then return false end
      local off, state = ctx.line_offset, ctx.state
      -- the plugin copies typed text to pyright's copy only after blink asks, so pyright sees the line one key behind.
      -- Copy it first; skip if the line count changed, since the plugin's own sync expects the old count.
      local e = state.edit_state
      local lines = vim.api.nvim_buf_get_lines(e.buf, 0, -1, false)
      if #lines == e.end_line - e.start_line + 1 then
        require("ipynb.lsp").sync_shadow_region(state, e.start_line, e.end_line + 1, lines, state.cells[e.cell_idx].type)
      end
      local function back(r)
        if r then r.start.line, r["end"].line = r.start.line - off, r["end"].line - off end
      end
      params = require("ipynb.lsp.util").rewrite_params(params, state, true, off)
      handler = handler or vim.lsp.handlers[method]
      -- send via the shadow buffer so this interceptor doesn't run again
      return client:request(method, params, function(err, result, ...)
        for _, item in ipairs(result and (result.items or result) or {}) do
          local te = item.textEdit
          if te then back(te.range); back(te.insert); back(te.replace) end
          if item.additionalTextEdits then
            local kept = {}
            for _, edit in ipairs(item.additionalTextEdits) do
              back(edit.range)
              local r, text = edit.range, vim.trim(edit.newText)
              if r.start.line >= 0 and r["end"].line < #lines then
                table.insert(kept, edit)
              elseif text:match("^from ") or text:match("^import ") then
                -- auto-import aimed at another cell: put it at the top of this cell, like VS Code notebooks
                table.insert(kept, { range = { start = { line = 0, character = 0 }, ["end"] = { line = 0, character = 0 } }, newText = text .. "\n" })
              end
            end
            item.additionalTextEdits = kept
          end
        end
        local d = result and result.itemDefaults and result.itemDefaults.editRange
        if d then
          if d.start then back(d) else back(d.insert); back(d.replace) end
        end
        return handler(err, result, ...)
      end, state.shadow_buf)
    end)

    -- shortcut: ipynb.nvim's rename rebuilds the cell list without place_markers (every other rebuild calls it), so
    -- cells lose their extmarks and everything says "No cell at cursor". Re-place them after every rebuild.
    -- Remove once fixed upstream.
    local sync = cells.sync_cells_from_facade
    cells.sync_cells_from_facade = function(state, ...)
      sync(state, ...)
      cells.place_markers(state)
    end

    -- shortcut: ipynb.nvim shifts prepareRename from the cell editor to notebook lines but doesn't shift the reply back,
    -- so rename inside a cell reads past the cell's end ("Index out of bounds"). Remove once fixed upstream.
    require("ipynb.lsp.request").register_interceptor("textDocument/prepareRename", function(ctx, method, params, handler, client)
      if not ctx.is_edit_buf then return false end
      local off = ctx.line_offset
      params = require("ipynb.lsp.util").rewrite_params(params, ctx.state, true, off)
      handler = handler or vim.lsp.handlers[method]
      -- send via the shadow buffer so this interceptor doesn't run again
      return client:request(method, params, function(err, result, ...)
        local r = result and (result.range or (result.start and result))
        if r then r.start.line, r["end"].line = r.start.line - off, r["end"].line - off end
        return handler(err, result, ...)
      end, ctx.state.shadow_buf)
    end)
  end,
}
