return {
  {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    config = function()
      --set up. idk what it is just follow the guide
      require('nvim-treesitter').setup {
        install_dir = vim.fn.stdpath('data') .. '/site'
      }
      -- Install our language
      require('nvim-treesitter').install({ 'rust', 'javascript', 'lua', 'vim', 'vimdoc', 'php', 'html', 'dart', 'python',
        'gdscript', 'java', 'c', 'cpp', 'markdown', 'markdown_inline', 'svelte', "html",
        "css",
        "javascript",
        "typescript",
        "tsx", }):wait(300000)
    end
  }
}
