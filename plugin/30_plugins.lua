vim.api.nvim_create_autocmd('PackChanged', {
  group = 'custom-config',
  callback = function(args)
    local name, kind = args.data.spec.name, args.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
      if not args.data.active then vim.cmd.packadd('nvim-treesitter') end
      require('nvim-treesitter').update({}, { summary = true })
    end
  end,
})

vim.pack.add({
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',
  'https://github.com/folke/ts-comments.nvim',
  'https://github.com/nvim-mini/mini.nvim',
  { src = 'https://github.com/folke/snacks.nvim', version = vim.version.range('^2') },
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('^1') },
  'https://github.com/sainnhe/gruvbox-material',
})

do
  -- vim.g.gruvbox_material_background = 'hard'
  vim.g.gruvbox_material_diagnostic_virtual_text = 'colored'
  vim.g.gruvbox_material_foreground = 'mix'

  vim.cmd.colorscheme('gruvbox-material')

  vim.api.nvim_set_hl(0, 'CurSearch', { link = 'Search' })

  if vim.g.neovide then
    vim.api.nvim_set_hl(0, 'DiagnosticUnnecessary', { undercurl = true, sp = '#626262' })
  else
    vim.api.nvim_set_hl(0, 'DiagnosticUnnecessary', { dim = true })
  end
end

require('mini.icons').setup()

require('mini.misc').setup()
MiniMisc.setup_restore_cursor()

require('mini.notify').setup()
require('mini.sessions').setup()

require('mini.statusline').setup({
  use_icons = true,
  content = {
    active = function()
      local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
      mode = string.upper(mode)

      -- local macro_recording = utils.status.macro_recording({})
      local git = MiniStatusline.section_git({ trunc_width = 40 })
      local diff = MiniStatusline.section_diff({ trunc_width = 75, icon = '' })
      local filename = (vim.bo.buftype == 'terminal' and '%t' or "%{expand('%:.')}%m%r") -- MiniStatusline.section_filename({ trunc_width = 140 })
      local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 75, icon = '', signs = { ERROR = '󰅚 ', WARN = '󰀪 ', INFO = '󰋽 ', HINT = '󰌶 ' } })
      local search = MiniStatusline.section_searchcount({ trunc_width = 75 })
      local lsp = MiniStatusline.section_lsp({ trunc_width = 75 }) -- utils.status.lsp({ trunc_width = 100 }) -- MiniStatusline.section_lsp({ trunc_width = 75 })
      local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })
      local location = MiniStatusline.section_location({ trunc_width = 75 })
      local percentage = '%P'

      return MiniStatusline.combine_groups({
        { hl = mode_hl, strings = { mode } },
        { hl = 'MiniStatuslineDevinfo', strings = { git, diff } },
        '%<',
        { hl = 'MiniStatuslineFilename', strings = { filename } },
        { hl = 'MiniStatuslineDevinfo', strings = { diagnostics } },
        '%=',
        { hl = 'MiniStatuslineDevinfo', strings = { search } },
        '%=',
        { hl = 'MiniStatuslineDevinfo', strings = { lsp } },
        { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
        { hl = mode_hl, strings = { location, percentage } },
      })
    end,
  },
})

require('mini.tabline').setup({
  format = function(buf_id, label)
    local suffix = vim.bo[buf_id].modified and ' ' or '  '
    local default_formatted = MiniTabline.default_format(buf_id, label)
    return ' ' .. default_formatted .. suffix
  end,
  tabpage_section = 'right',
})

require('snacks').setup({
  image = {
    enabled = true,
    force = vim.env.TERM_PROGRAM == 'rex',
  },
  indent = {
    enabled = true,
    indent = { char = '▏', only_scope = false },
    scope = { char = '▏', hl = 'SnacksIndent' },
    animate = { enabled = false },
  },
  picker = {
    enabled = true,
    layout = {
      layout = {
        backdrop = false,
      },
    },
    win = {
      input = {
        keys = {
          ['<Esc>'] = { 'close', mode = { 'n', 'i' } },
        },
      },
    },
  },
  scope = { enabled = true },
})

do
  local languages = {
    'astro',
    'bash',
    'c',
    'cmake',
    'cpp',
    'css',
    'csv',
    'cuda',
    'diff',
    'dockerfile',
    'editorconfig',
    'gdscript',
    'git_config',
    'git_rebase',
    'gitattributes',
    'gitcommit',
    'gitignore',
    'glsl',
    'go',
    'hlsl',
    'html',
    'html_tags',
    'javascript',
    'jsdoc',
    'json',
    'json5',
    'jsx',
    'just',
    'lua',
    'luadoc',
    'make',
    'markdown',
    'markdown_inline',
    'ninja',
    'nu',
    'printf',
    'python',
    'regex',
    'rust',
    'scss',
    'sql',
    'squirrel',
    'svelte',
    'toml',
    'tsx',
    'typescript',
    'typst',
    'vim',
    'vimdoc',
    'wgsl',
    'xml',
    'yaml',
    'zig',
  }

  require('nvim-treesitter').install(languages)

  vim.api.nvim_create_autocmd('FileType', {
    group = 'custom-config',
    callback = function(args)
      local bufnr = args.buf
      local lang = vim.treesitter.language.get_lang(vim.bo[bufnr].filetype)
      if not lang or not vim.list_contains(languages, lang) then return end

      local ok, err = pcall(vim.treesitter.start, bufnr, lang)
      if not ok then
        vim.notify(('treesitter failed for buffer %d: %s'):format(bufnr, err), vim.log.levels.WARN)
        return
      end

      if vim.treesitter.query.get(lang, 'indents') then vim.bo[bufnr].indentexpr = require('nvim-treesitter').indentexpr end

      if lang ~= 'diff' and vim.treesitter.query.get(lang, 'folds') then
        vim.schedule(function()
          if not vim.api.nvim_buf_is_valid(bufnr) then return end
          for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
            if not vim.wo[win].diff then
              vim.wo[win][0].foldmethod = 'expr'
              vim.wo[win][0].foldexpr = vim.treesitter.foldexpr
            end
          end
        end)
      end
    end,
  })

  require('nvim-treesitter-textobjects').setup({
    select = {
      lookahead = true,
      include_surrounding_whitespace = false,
    },
    move = {
      set_jumps = true,
    },
  })

  local ts_select = function(query) require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects') end
  local ts_move = function(method, query) require('nvim-treesitter-textobjects.move')[method](query, 'textobjects') end
  local ts_swap = function(method, query) require('nvim-treesitter-textobjects.swap')[method](query) end

  vim.keymap.set({ 'x', 'o' }, 'ak', function() ts_select('@block.outer') end, { desc = 'Around block' })
  vim.keymap.set({ 'x', 'o' }, 'ik', function() ts_select('@block.inner') end, { desc = 'Inside block' })
  vim.keymap.set({ 'x', 'o' }, 'ac', function() ts_select('@call.outer') end, { desc = 'Around function call' })
  vim.keymap.set({ 'x', 'o' }, 'ic', function() ts_select('@call.inner') end, { desc = 'Inside function call' })
  vim.keymap.set({ 'x', 'o' }, 'as', function() ts_select('@class.outer') end, { desc = 'Around class' })
  vim.keymap.set({ 'x', 'o' }, 'is', function() ts_select('@class.inner') end, { desc = 'Inside class' })
  vim.keymap.set({ 'x', 'o' }, 'af', function() ts_select('@function.outer') end, { desc = 'Around method/function definition' })
  vim.keymap.set({ 'x', 'o' }, 'if', function() ts_select('@function.inner') end, { desc = 'Inside method/function definition' })
  vim.keymap.set({ 'x', 'o' }, 'ao', function() ts_select('@loop.outer') end, { desc = 'Around loop' })
  vim.keymap.set({ 'x', 'o' }, 'io', function() ts_select('@loop.inner') end, { desc = 'Inside loop' })
  vim.keymap.set({ 'x', 'o' }, 'aa', function() ts_select('@parameter.outer') end, { desc = 'Around argument' })
  vim.keymap.set({ 'x', 'o' }, 'ia', function() ts_select('@parameter.inner') end, { desc = 'Inside argument' })
  vim.keymap.set({ 'x', 'o' }, 'a?', function() ts_select('@conditional.outer') end, { desc = 'Around conditional' })
  vim.keymap.set({ 'x', 'o' }, 'i?', function() ts_select('@conditional.inner') end, { desc = 'Inside conditional' })

  vim.keymap.set({ 'n', 'x', 'o' }, ']k', function() ts_move('goto_next_start', '@block.outer') end, { desc = 'Next block start' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']c', function() ts_move('goto_next_start', '@call.outer') end, { desc = 'Next function call start' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']s', function() ts_move('goto_next_start', '@class.outer') end, { desc = 'Next class start' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']f', function() ts_move('goto_next_start', '@function.outer') end, { desc = 'Next method/function definition start' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']o', function() ts_move('goto_next_start', '@loop.outer') end, { desc = 'Next loop start' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']a', function() ts_move('goto_next_start', '@parameter.inner') end, { desc = 'Next argument start' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']?', function() ts_move('goto_next_start', '@conditional.outer') end, { desc = 'Next conditional start' })

  vim.keymap.set({ 'n', 'x', 'o' }, ']K', function() ts_move('goto_next_end', '@block.outer') end, { desc = 'Next block end' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']C', function() ts_move('goto_next_end', '@call.outer') end, { desc = 'Next function call end' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']S', function() ts_move('goto_next_end', '@class.outer') end, { desc = 'Next class end' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']F', function() ts_move('goto_next_end', '@function.outer') end, { desc = 'Next method/function definition end' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']O', function() ts_move('goto_next_end', '@loop.outer') end, { desc = 'Next loop end' })
  vim.keymap.set({ 'n', 'x', 'o' }, ']A', function() ts_move('goto_next_end', '@parameter.inner') end, { desc = 'Next argument end' })

  vim.keymap.set({ 'n', 'x', 'o' }, '[k', function() ts_move('goto_previous_start', '@block.outer') end, { desc = 'Previous block start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[c', function() ts_move('goto_previous_start', '@call.outer') end, { desc = 'Previous function call start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[s', function() ts_move('goto_previous_start', '@class.outer') end, { desc = 'Previous class start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[f', function() ts_move('goto_previous_start', '@function.outer') end, { desc = 'Previous method/function definition start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[o', function() ts_move('goto_previous_start', '@loop.outer') end, { desc = 'Previous loop start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[a', function() ts_move('goto_previous_start', '@parameter.inner') end, { desc = 'Previous argument start' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[?', function() ts_move('goto_previous_start', '@conditional.outer') end, { desc = 'Previous conditional start' })

  vim.keymap.set({ 'n', 'x', 'o' }, '[K', function() ts_move('goto_previous_end', '@block.outer') end, { desc = 'Previous block end' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[C', function() ts_move('goto_previous_end', '@call.outer') end, { desc = 'Previous function call end' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[S', function() ts_move('goto_previous_end', '@class.outer') end, { desc = 'Previous class end' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[F', function() ts_move('goto_previous_end', '@function.outer') end, { desc = 'Previous method/function definition end' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[O', function() ts_move('goto_previous_end', '@loop.outer') end, { desc = 'Previous loop end' })
  vim.keymap.set({ 'n', 'x', 'o' }, '[A', function() ts_move('goto_previous_end', '@parameter.inner') end, { desc = 'Previous argument end' })

  vim.keymap.set('n', '>K', function() ts_swap('swap_next', '@block.outer') end, { desc = 'Swap next block' })
  vim.keymap.set('n', '>C', function() ts_swap('swap_next', '@call.outer') end, { desc = 'Swap next function call' })
  vim.keymap.set('n', '>S', function() ts_swap('swap_next', '@class.outer') end, { desc = 'Swap next class' })
  vim.keymap.set('n', '>F', function() ts_swap('swap_next', '@function.outer') end, { desc = 'Swap next method/function definition' })
  vim.keymap.set('n', '>O', function() ts_swap('swap_next', '@loop.outer') end, { desc = 'Swap next loop' })
  vim.keymap.set('n', '>A', function() ts_swap('swap_next', '@parameter.inner') end, { desc = 'Swap next argument' })

  vim.keymap.set('n', '<lt>K', function() ts_swap('swap_previous', '@block.outer') end, { desc = 'Swap previous block' })
  vim.keymap.set('n', '<lt>C', function() ts_swap('swap_previous', '@call.outer') end, { desc = 'Swap previous function call' })
  vim.keymap.set('n', '<lt>S', function() ts_swap('swap_previous', '@class.outer') end, { desc = 'Swap previous class' })
  vim.keymap.set('n', '<lt>F', function() ts_swap('swap_previous', '@function.outer') end, { desc = 'Swap previous method/function definition' })
  vim.keymap.set('n', '<lt>O', function() ts_swap('swap_previous', '@loop.outer') end, { desc = 'Swap previous loop' })
  vim.keymap.set('n', '<lt>A', function() ts_swap('swap_previous', '@parameter.inner') end, { desc = 'Swap previous argument' })

  local ts_repeat_move = require('nvim-treesitter-textobjects.repeatable_move')
  vim.keymap.set({ 'n', 'x', 'o' }, ';', ts_repeat_move.repeat_last_move, { desc = 'Repeat last move' })
  vim.keymap.set({ 'n', 'x', 'o' }, ',', ts_repeat_move.repeat_last_move_opposite, { desc = 'Repeat last move opposite' })
  vim.keymap.set({ 'n', 'x', 'o' }, 'f', ts_repeat_move.builtin_f_expr, { expr = true, desc = 'Repeatable f' })
  vim.keymap.set({ 'n', 'x', 'o' }, 'F', ts_repeat_move.builtin_F_expr, { expr = true, desc = 'Repeatable F' })
  vim.keymap.set({ 'n', 'x', 'o' }, 't', ts_repeat_move.builtin_t_expr, { expr = true, desc = 'Repeatable t' })
  vim.keymap.set({ 'n', 'x', 'o' }, 'T', ts_repeat_move.builtin_T_expr, { expr = true, desc = 'Repeatable T' })
end

vim.lsp.enable({
  'astro',
  'biome',
  'clangd',
  'cssls',
  'denols',
  'emmet_language_server',
  'eslint',
  'gdscript',
  'gopls',
  'html',
  'jsonls',
  'lua_ls',
  'marksman',
  'mise',
  'nushell',
  'oxfmt',
  'oxlint',
  'ruff',
  'rust_analyzer',
  'stylua',
  'svelte',
  'tinymist',
  'tombi',
  'tsc',
  'ty',
  'yamlls',
  'zls',
})

vim.lsp.document_color.enable(true, nil, { style = 'virtual' })
-- vim.lsp.inline_completion.enable(true, nil)

require('mini.ai').setup({
  custom_textobjects = {
    b = false,
    f = false,
    a = false,
    ['?'] = false,
  },
  mappings = {
    around_next = '',
    inside_next = '',
    around_last = '',
    inside_last = '',
    goto_left = '',
    goto_right = '',
  },
  silent = true,
})

do
  local miniclue = require('mini.clue')
  miniclue.setup({
    triggers = {
      -- Leader triggers
      { mode = { 'n', 'x' }, keys = '<Leader>' },
      -- Bracket
      { mode = { 'n', 'x' }, keys = '[' },
      { mode = { 'n', 'x' }, keys = ']' },
      -- Built-in completion
      { mode = 'i', keys = '<C-x>' },
      -- `g` key
      { mode = { 'n', 'x' }, keys = 'g' },
      -- Marks
      { mode = { 'n', 'x' }, keys = "'" },
      { mode = { 'n', 'x' }, keys = '`' },
      -- Registers
      { mode = { 'n', 'x' }, keys = '"' },
      { mode = { 'i', 'c' }, keys = '<C-r>' },
      -- Window commands
      { mode = 'n', keys = '<C-w>' },
      -- `z` key
      { mode = { 'n', 'x' }, keys = 'z' },
      -- Text objects
      { mode = { 'o', 'x' }, keys = 'a' },
      { mode = { 'o', 'x' }, keys = 'i' },
      -- Swap
      { mode = 'n', keys = '>' },
      { mode = 'n', keys = '<' },
      -- mini.surround
      { mode = { 'n', 'x' }, keys = 's' },
    },
    clues = {
      -- Enhance this by adding descriptions for <Leader> mapping groups
      miniclue.gen_clues.square_brackets(),
      miniclue.gen_clues.builtin_completion(),
      miniclue.gen_clues.g(),
      miniclue.gen_clues.marks(),
      miniclue.gen_clues.registers({ show_contents = true }),
      miniclue.gen_clues.windows(),
      miniclue.gen_clues.z(),
    },
    window = {
      config = {
        border = 'solid',
        width = 42,
      },
    },
  })
end

require('ts-comments').setup()

require('mini.diff').setup({
  view = {
    style = 'sign',
    signs = { add = '▌', change = '▌', delete = '𝅋' },
  },
  source = {
    require('mini.diff').gen_source.git(),
    require('mini.diff').gen_source.none(),
  },
  mappings = {
    apply = '',
    reset = '',
    textobject = 'gh',
    goto_first = '[H',
    goto_prev = '[h',
    goto_next = ']h',
    goto_last = ']H',
  },
})

require('mini.files').setup({
  mappings = {
    go_in_plus = '<CR>',
  },
  options = {
    use_as_default_explorer = false,
  },
  windows = {
    preview = false,
  },
})

vim.api.nvim_create_autocmd('User', {
  group = 'custom-config',
  pattern = 'MiniFilesWindowOpen',
  callback = function(args) vim.api.nvim_win_set_config(args.data.win_id, { border = 'solid' }) end,
})
vim.api.nvim_create_autocmd('User', {
  group = 'custom-config',
  pattern = 'MiniFilesActionMove',
  callback = function(args) Snacks.rename.on_rename_file(args.data.from, args.data.to) end,
})

require('mini.git').setup()

vim.api.nvim_create_autocmd('FileType', {
  group = 'custom-config',
  pattern = { 'git', 'diff', 'gitdiff' },
  callback = function(args)
    for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
      vim.wo[win][0].foldmethod = 'expr'
      vim.wo[win][0].foldexpr = MiniGit.diff_foldexpr
    end
  end,
})

require('mini.move').setup()

require('mini.pairs').setup({
  mappings = {
    ['('] = { neigh_pattern = '^[^\\][%s%)%]%},;>:"\'`]' },
    ['['] = { neigh_pattern = '^[^\\][%s%)%]%},;>:"\'`]' },
    ['{'] = { neigh_pattern = '^[^\\][%s%)%]%},;>:"\'`]' },
    ['"'] = { neigh_pattern = '^[%s%(%[%{,=:][%s%)%]%},;>:]' },
    ["'"] = { neigh_pattern = '^[%s%(%[%{,=:][%s%)%]%},;>:]' },
    ['`'] = { neigh_pattern = '^[^\\`][%s%)%]%},;>:]' },
  },
})

require('mini.surround').setup({ silent = true })

require('blink.cmp').setup({
  keymap = {
    preset = 'none',
    ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
    ['<C-e>'] = { 'hide', 'fallback' },
    ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
    ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
    ['<Up>'] = { 'select_prev', 'fallback' },
    ['<Down>'] = { 'select_next', 'fallback' },
    ['<C-p>'] = { 'select_prev', 'fallback_to_mappings' },
    ['<C-n>'] = { 'select_next', 'fallback_to_mappings' },
    ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
    ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
    ['<C-s>'] = { 'show_signature', 'hide_signature', 'fallback' },
  },
  cmdline = { enabled = false },
  completion = {
    list = { selection = { preselect = true, auto_insert = false } },
    trigger = {
      prefetch_on_insert = false,
      show_on_accept_on_trigger_character = false,
    },
    menu = {
      max_height = 12,
      scrollbar = true,
      draw = {
        columns = {
          { 'kind_icon' },
          { 'label', 'label_description', gap = 1 },
          { 'kind' },
        },
      },
    },
    accept = {
      auto_brackets = { enabled = false },
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 0,
      window = {
        border = 'padded',
      },
    },
  },
  sources = {
    providers = {
      lsp = {
        transform_items = function(_, items)
          for _, item in ipairs(items) do
            if item.client_name == 'emmet_language_server' then item.score_offset = -15 end
            if item.client_name == 'tsc' and item.label == 'Symbol' then item.score_offset = -50 end
          end
          return items
        end,
      },
      snippets = {
        opts = {
          friendly_snippets = false,
          search_paths = { vim.fn.stdpath('config') .. '/after/snippets' },
          extended_filetypes = {
            javascriptreact = { 'javascript' },
            typescriptreact = { 'typescript' },
          },
        },
      },
    },
  },
  fuzzy = {
    implementation = 'rust',
    frecency = { enabled = false },
  },
  signature = {
    enabled = true,
    trigger = {
      show_on_trigger_character = false,
      show_on_insert_on_trigger_character = false,
    },
    window = {
      border = 'solid',
      show_documentation = true,
    },
  },
})

-- Prevent blink.cmp from expanding $TM_SELECTED_TEXT with the clipboard register
require('blink.cmp.sources.snippets.default.builtin').lazy.TM_SELECTED_TEXT = nil
