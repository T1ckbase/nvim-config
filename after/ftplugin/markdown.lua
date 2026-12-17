vim.opt_local.linebreak = true
vim.opt_local.wrap = true

vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. ' | ' or '') .. 'setlocal linebreak< wrap<'
