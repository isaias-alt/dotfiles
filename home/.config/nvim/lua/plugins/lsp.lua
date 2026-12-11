require('mason').setup()

-- Keep all 16 LSP servers plus formatters installed via Mason.
-- Biome and oxfmt are installed for formatting only (never enabled as linters/LSPs).
require('mason-tool-installer').setup({
  ensure_installed = {
    -- LSP servers
    'astro-language-server',
    'bash-language-server',
    'css-lsp',
    'emmet-language-server',
    'eslint-lsp',
    'gopls',
    'html-lsp',
    'json-lsp',
    'lua-language-server',
    'marksman',
    'mdx-analyzer',
    'rust-analyzer',
    'taplo',
    'tailwindcss-language-server',
    'typescript-language-server',
    'yaml-language-server',
    -- Formatters
    'biome',
    'oxfmt',
    'prettier',
    'prettierd',
    'stylua',
  },
  auto_update = false,
  run_on_start = true,
})

local capabilities = {
  workspace = {
    fileOperations = {
      didRename = true,
      willRename = true,
    },
  },
}

vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(capabilities),
})

-- Only enable these 16 LSP servers; anything else installed in Mason stays off.
vim.lsp.enable({
  'astro',
  'bashls',
  'cssls',
  'emmet_language_server',
  'eslint',
  'gopls',
  'html',
  'jsonls',
  'lua_ls',
  'marksman',
  'mdx_analyzer',
  'rust_analyzer',
  'taplo',
  'tailwindcss',
  'ts_ls',
  'yamlls',
})
