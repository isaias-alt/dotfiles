local TS = require('nvim-treesitter')

local ensure_installed = {
  'astro',
  'bash',
  'css',
  'diff',
  'dockerfile',
  'go',
  'html',
  'javascript',
  'jsdoc',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'nix',
  'rust',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
}

local function install_parsers()
  TS.install(ensure_installed)
end

if vim.fn.executable('tree-sitter') == 1 then
  install_parsers()
else
  vim.api.nvim_create_autocmd('User', {
    pattern = 'MasonToolsUpdateCompleted',
    once = true,
    callback = install_parsers,
  })
end

require('treesitter-autoinstall').setup()

-- Reuse existing grammars for jsonc and mdx
vim.treesitter.language.register('json', 'jsonc')
vim.treesitter.language.register('markdown', 'mdx')

-- Enable Treesitter highlighting and indentation for any buffer with a parser
local treesitter_group = vim.api.nvim_create_augroup('TreesitterStart', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
  group = treesitter_group,
  callback = function(ev)
    if ev.match == 'checkhealth' then
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) then
          pcall(vim.treesitter.stop, ev.buf)
        end
      end)
      return
    end
    local ok = pcall(vim.treesitter.start, ev.buf)
    if ok then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
