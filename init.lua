vim.filetype.add({
  extension = {
    effect = 'hlsl',
  },
  pattern = {
    ['%.gitconfig%-.*'] = 'gitconfig',
  },
})

vim.api.nvim_create_augroup('custom-config', {})

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
