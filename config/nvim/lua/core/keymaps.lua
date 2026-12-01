-- Execute Lua code
vim.keymap.set("n", "<space><space>x", "<cmd>source %<CR>", { desc = "Source current file" })
vim.keymap.set("n", "<space>x", ":.lua<CR>", { desc = "Execute current line" })
vim.keymap.set("v", "<space>x", ":lua<CR>", { desc = "Execute visual selection" })

-- Quickfix list navigation
vim.keymap.set("n", "<M-j>", "<cmd>cnext<CR>", { desc = "Next quickfix item" })
vim.keymap.set("n", "<M-k>", "<cmd>cprev<CR>", { desc = "Previous quickfix item" })

-- Diagnostics
vim.keymap.set("n", "<space>cd", "<cmd>lua vim.diagnostic.open_float()<CR>", { desc = "Line diagnostics" })

-- Paragraph Jumps (For Molten/Jupyter)
vim.keymap.set("n", "}", "}j^", { desc = "Top of next paragraph" })
vim.keymap.set("n", "{", "{k^", { desc = "Bottom of previous paragraph" })

-- set lsp config, only what lsp is attach btw
-- vim.api.nvim_create_autocmd('LspAttach', {
--   desc = 'LSP Keybindings',
--   callback = function(event)
--     local opts = { buffer = event.buf, desc = "Rename symbol" }
--
--     -- Option 1: Map to <leader>rn (Rename)
--     vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
--   end
-- })

vim.keymap.set("n", "<space>fm", function() vim.lsp.buf.format() end)
-- Trigger code actions in Normal and Visual mode
-- vim.keymap.set({ "n", "v" }, "<space>ca", vim.lsp.buf.code_action, { desc = "LSP Code Action" })

-- Define the toggle logic
local function toggle_fold_level(level)
  -- If the current fold level matches the target, open everything (99)
  if vim.wo.foldlevel == level then
    vim.wo.foldlevel = 99
  else
    -- Otherwise, snap the folds to the requested level
    vim.wo.foldlevel = level
  end
end

-- Map the keys to the local function
vim.keymap.set("n", "z1", function() toggle_fold_level(0) end, { desc = "Toggle fold at Tier 1 (H1)" })
vim.keymap.set("n", "z2", function() toggle_fold_level(1) end, { desc = "Toggle fold at Tier 2 (H2)" })
vim.keymap.set("n", "z3", function() toggle_fold_level(2) end, { desc = "Toggle fold at Tier 3 (H3)" })


vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP keymaps",
  callback = function(event)
    -- Options to make the keymap specific to the current buffer
    local opts = { buffer = event.buf, silent = true }

    -- Go to definition
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)

    -- Hover documentation (Explicitly mapping K ensures consistency)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    -- References, rename, code action: use built-in grr, grn, gra
  end,
})

vim.keymap.set("n", "<leader>dj", "<cmd>Journal<CR>", { desc = "Open today's journal", silent = true })
vim.keymap.set("n", "<leader>dp", "<cmd>Pathway<CR>", { desc = "Open today's pathway", silent = true })
vim.keymap.set("n", "<leader>dt", "<cmd>TodoList<CR>", { desc = "Open todo.md", silent = true })

vim.keymap.set("v", "<leader>p", "\"_dP")

-- Clear search highlight
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
