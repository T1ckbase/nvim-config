vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.filetype.add({
  extension = {
    effect = 'hlsl',
  },
  pattern = {
    ['%.gitconfig%-.*'] = 'gitconfig',
  },
})

vim.api.nvim_create_augroup('custom-config', {})

vim.cmd.packadd('nvim.difftool')
vim.cmd.packadd('nvim.undotree')
