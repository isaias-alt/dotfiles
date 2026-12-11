local function gh(repo)
  return 'https://github.com/' .. repo
end

-- Run :TSUpdate whenever nvim-treesitter is installed or updated
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('PackHooks', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  -- Colorscheme & UI
  { src = gh('Kopihue/one-dark-pro-max') },
  { src = gh('nvim-mini/mini.icons') },
  { src = gh('folke/snacks.nvim') },
  { src = gh('folke/trouble.nvim') },
  { src = gh('nvim-lualine/lualine.nvim') },
  { src = gh('esmuellert/codediff.nvim') },
  -- Editor & Git
  { src = gh('stevearc/conform.nvim') },
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
  { src = gh('mks-h/treesitter-autoinstall.nvim') },
  { src = gh('nvim-mini/mini.pairs') },
  { src = gh('windwp/nvim-ts-autotag') },
  { src = gh('craftzdog/mini.diff'), version = 'feat/grouping' },
  { src = gh('saghen/blink.cmp'), version = vim.version.range('^1') },
  { src = gh('folke/todo-comments.nvim') },
  { src = gh('lewis6991/gitsigns.nvim') },
  { src = gh('linrongbin16/gitlinker.nvim') },
  { src = gh('brenoprata10/nvim-highlight-colors') },
  -- LSP & Tooling
  { src = gh('neovim/nvim-lspconfig') },
  { src = gh('mason-org/mason.nvim') },
  { src = gh('WhoIsSethDaniel/mason-tool-installer.nvim') },
  -- Utilities
  { src = gh('stevearc/oil.nvim') },
}, { confirm = false })

require('plugins.colorscheme')
require('plugins.ui')
require('plugins.treesitter')
require('plugins.editor')
require('plugins.lsp')
require('plugins.util')
require('plugins.keymaps')
