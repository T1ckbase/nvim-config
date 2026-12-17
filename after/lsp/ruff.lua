---@type vim.lsp.Config
return {
  cmd = { 'uv', 'run', 'ruff', 'server' },
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, function(name, path)
      if name == 'ruff.toml' or name == '.ruff.toml' then return true end
      if name ~= 'pyproject.toml' then return false end

      local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(path, name))
      if not ok then return false end

      for _, line in ipairs(lines) do
        if line:match('^%s*%[+%s*tool%.ruff[%s%.%]]') or line:match('^%s*tool%.ruff[%s%.=]') then return true end
      end

      return false
    end)

    if root then on_dir(root) end
  end,
}
