local icons = require('utils.icons')

-- Completion
---@module 'blink.cmp'
---@type blink.cmp.Config
require('blink.cmp').setup({
  snippets = {
    preset = 'default',
  },
  completion = {
    accept = {
      auto_brackets = {
        enabled = true,
      },
    },
    menu = {
      border = 'none',
      draw = {
        treesitter = { 'lsp' },
      },
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
  },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },
  -- Keep native Neovim command-line behavior without popups
  cmdline = {
    enabled = false,
  },
  keymap = {
    preset = 'enter',
    ['<C-y>'] = { 'select_and_accept' },
  },
  appearance = {
    kind_icons = icons.kinds,
  },
})

-- Auto-pairs and HTML/JSX auto-tags
require('mini.pairs').setup({
  modes = { insert = true, command = false, terminal = false },
})
require('nvim-ts-autotag').setup({})

-- Inline diff overlay (craftzdog/mini.diff feat/grouping)
require('mini.diff').setup({
  view = {
    overlay_style = 'hunk',
  },
  mappings = {
    goto_next = ']c',
    goto_prev = '[c',
  },
})

-- Highlight TODO/FIXME/NOTE comments
require('todo-comments').setup()

-- Git signs, inline blame, and permalinks
require('gitsigns').setup({
  current_line_blame = true,
})
require('gitlinker').setup()

-- Formatting on save (supports Biome without touching project linting)
local biome_or_prettier = { 'biome', 'oxfmt', 'prettierd', 'prettier', stop_after_first = true }
local prettier_chain = { 'oxfmt', 'prettierd', 'prettier', stop_after_first = true }

require('conform').setup({
  default_format_opts = {
    timeout_ms = 3000,
    async = false,
    quiet = false,
    lsp_format = 'fallback',
  },
  formatters_by_ft = {
    astro = prettier_chain,
    bash = { 'shfmt' },
    css = biome_or_prettier,
    html = prettier_chain,
    javascript = biome_or_prettier,
    javascriptreact = biome_or_prettier,
    json = biome_or_prettier,
    jsonc = biome_or_prettier,
    less = prettier_chain,
    lua = { 'stylua' },
    markdown = prettier_chain,
    ['markdown.mdx'] = prettier_chain,
    scss = prettier_chain,
    sh = { 'shfmt' },
    typescript = biome_or_prettier,
    typescriptreact = biome_or_prettier,
    yaml = prettier_chain,
  },
  formatters = {
    biome = {
      -- Only run `biome format` when the project defines biome.json / biome.jsonc
      require_cwd = true,
    },
    oxfmt = {
      require_cwd = true,
    },
  },
  format_on_save = function(bufnr)
    if vim.b[bufnr].disable_autoformat then
      return
    end
    return {
      timeout_ms = 2000,
      lsp_format = 'fallback',
    }
  end,
})

-- Inline color previews
vim.lsp.document_color.enable(false)
require('nvim-highlight-colors').setup({
  render = 'background',
  enable_hex = true,
  enable_short_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_hsl_without_function = true,
  enable_ansi = true,
  enable_var_usage = true,
  enable_tailwind = false,
})
