-- 1. Set the variant
vim.g.sonokai_style = 'atlantis'

-- 2. Source the actual theme file directly to bypass the nesting block
vim.cmd('runtime colors/sonokai.vim')

-- 3. Tell Neovim this wrapper is the active theme so Telescope doesn't get confused
vim.g.colors_name = 'sonokai-atlantis'
