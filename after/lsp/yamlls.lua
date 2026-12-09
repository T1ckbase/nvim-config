---@type vim.lsp.Config
return {
  cmd = { 'pnpm', 'dlx', '--silent', 'yaml-language-server@2.0.0', '--stdio' },
}
