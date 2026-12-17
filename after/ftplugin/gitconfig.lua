vim.opt_local.expandtab = false
vim.opt_local.tabstop = 4

vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. ' | ' or '') .. 'setlocal expandtab< tabstop<'
