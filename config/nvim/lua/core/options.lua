-- Set the leader key to Space
vim.g.mapleader = " "

-- Set the venv of this nvim to the one we use, for molten and stuff(idk just molten iguess)
vim.g.python3_host_prog = vim.fn.expand("~/.virtualenvs/neovim/bin/python3")

-- Standard Options
vim.opt.shiftwidth = 4
vim.opt.clipboard = "unnamedplus"
vim.opt.conceallevel = 0
vim.opt.number = true         -- Shows the absolute line number of the current line
vim.opt.relativenumber = true -- Shows relative line numbers for all other lines

-- Set folding to use Treesitter
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- Keep folds open by default when opening a file
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
