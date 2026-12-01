-- Highlight when yanking text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text.',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.hl_op({ higroup = 'IncSearch', timeout = 150 })
  end,
})

-- Start Tree-sitter for specific filetypes
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'lua', 'vim', 'php', 'html', 'dart', 'python', 'gdscript', 'java', 'rust', 'javascript', 'http', 'rest', 'css', 'typescript', 'tsx', 'svelte' },
  callback = function()
    vim.treesitter.start()
  end,
})

-- Capture your Ghostty terminal window ID when Neovim starts
local vim_window_id = vim.fn.system("xdotool getactivewindow"):gsub("%s+", "")

local function tex_focus_vim(delay_ms)
  -- vim.defer_fn is non-blocking, so Neovim won't freeze during the delay
  vim.defer_fn(function()
    vim.fn.system("xdotool windowfocus " .. vim_window_id)
    vim.cmd("redraw!")
  end, delay_ms)
end

local augroup = vim.api.nvim_create_augroup("vimtex_event_focus", { clear = true })

-- Yank focus back to Neovim 200ms after triggering forward search
vim.api.nvim_create_autocmd("User", {
  pattern = "VimtexEventView",
  group = augroup,
  callback = function()
    tex_focus_vim(200)
  end,
})

-- Inverse search refocus (mostly relevant if using a GUI Neovim client)
if vim.fn.has("gui_running") == 1 then
  vim.api.nvim_create_autocmd("User", {
    pattern = "VimtexEventViewReverse",
    group = augroup,
    callback = function()
      tex_focus_vim(0)
    end,
  })
end

-- Make every colorscheme use the terminal's background (transparent)
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("transparent-bg", { clear = true }),
  callback = function(args)
    -- light schemes keep their own background: the terminal is dark even in ink-light
    if not args.match:find("light") then
      for _, g in ipairs({
        "Normal", "NormalNC", "NormalFloat", "FloatBorder",
        "SignColumn", "EndOfBuffer", "LineNr", "FoldColumn",
        "TelescopeNormal", "TelescopeBorder",
      }) do
        -- keep the group's existing style (text color etc.), only drop the background
        local hl = vim.api.nvim_get_hl(0, { name = g, link = false })
        hl.bg, hl.ctermbg = nil, nil
        vim.api.nvim_set_hl(0, g, hl)
      end
    end

    -- No italics in any colorscheme
    for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
      if hl.italic or (hl.cterm and hl.cterm.italic) then
        hl.italic = nil
        if hl.cterm then hl.cterm.italic = nil end
        vim.api.nvim_set_hl(0, name, hl)
      end
    end

    -- ashen.nvim adds its own yank flash (deprecated, and blank after switching themes); keep only ours
    pcall(vim.api.nvim_del_augroup_by_name, "ashen_highlight_yank")
  end,
})

-- colorscheme when start: name set by the `theme` script, see ~/.config/themes
local ok, theme = pcall(vim.fn.readfile, vim.fn.expand("~/.config/themes/current/nvim"))
vim.cmd.colorscheme(ok and theme[1] or "ashen")

vim.api.nvim_create_user_command("Journal", function()
  -- Get the current date (e.g., 2026-09-06)
  local today = os.date("%Y-%m-%d")

  -- Define the directory for your journals
  -- You can change this to an absolute path like vim.fn.expand("~/Notes/journal/")
  local journal_dir = vim.fn.expand("~/Documents/MyNotes/journal/")
  local filepath = journal_dir .. today .. ".md"

  -- Create the journal directory if it doesn't already exist
  vim.fn.mkdir(journal_dir, "p")

  -- Open the file in the current buffer
  vim.cmd("edit " .. filepath)
end, { desc = "Open or create today's journal note" })

vim.api.nvim_create_user_command("Pathway", function()
  -- Get the current date (e.g., 2026-09-06)
  local today = os.date("%Y-%m-%d")

  -- Define the directory for your pathways
  -- You can change this to an absolute path like vim.fn.expand("~/Notes/pathway/")
  local pathway_dir = vim.fn.expand("~/Documents/MyNotes/pathway/")
  local filepath = pathway_dir .. today .. ".md"

  -- Create the pathway directory if it doesn't already exist
  vim.fn.mkdir(pathway_dir, "p")

  -- Open the file in the current buffer
  vim.cmd("edit " .. filepath)
end, { desc = "Open or create today's pathway note" })


vim.api.nvim_create_user_command("TodoList", function()
  local todolist_path = vim.fn.expand("~/Documents/MyNotes/todo.md")

  vim.cmd("edit " .. todolist_path)
end, { desc = "Open todo.md" })
