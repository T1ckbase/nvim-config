vim.api.nvim_create_autocmd('BufWritePost', {
  group = 'custom-config',
  desc = 'Warn after saving if trailing whitespace exists',
  callback = function(args)
    local bufnr = args.buf

    -- Skip buffers where this is not useful.
    if not vim.api.nvim_buf_is_valid(bufnr) then return end
    if vim.bo[bufnr].buftype ~= '' or vim.bo[bufnr].binary or not vim.bo[bufnr].modifiable then return end
    local ec = vim.b[bufnr].editorconfig
    if type(ec) == 'table' and ec.trim_trailing_whitespace == 'true' then return end

    -- Search only until the first match, without moving the cursor.
    vim.api.nvim_buf_call(bufnr, function()
      local lnum = vim.fn.search([[\s\+$]], 'nw')
      if lnum > 0 then vim.notify(('Trailing whitespace detected on line %d'):format(lnum), vim.log.levels.WARN, { title = 'Save warning' }) end
    end)
  end,
})

-- vim.api.nvim_create_autocmd('CmdlineChanged', {
--   group = 'custom-config',
--   pattern = ':', -- { ':', '/', '?' },
--   callback = function()
--     vim.fn.wildtrigger()
--   end,
-- })

vim.api.nvim_create_autocmd('FileType', {
  group = 'custom-config',
  callback = function()
    vim.opt_local.formatoptions:remove({ 't', 'c', 'r', 'o' })
    vim.opt_local.formatoptions:append('B')
  end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = 'custom-config',
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    if client:supports_method('textDocument/hover', args.buf) then
      vim.keymap.set('n', 'K', function() vim.lsp.buf.hover({ max_width = 100, max_height = 20, border = 'solid' }) end, { buf = args.buf, desc = 'vim.lsp.buf.hover()' })
    end
  end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
  group = 'custom-config',
  callback = function()
    vim.hl.on_yank({ timeout = 80 })
    -- vim.hl.hl_op({ timeout = 80 }) -- neovim 0.13
  end,
})
