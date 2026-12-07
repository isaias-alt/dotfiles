local parsers = {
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

return {
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    branch = 'main',
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install(parsers)

      -- jsonc has no separate parser; reuse the json grammar for it
      vim.treesitter.language.register('json', 'jsonc')

      -- same for mdx: detect the extension and reuse the markdown grammar
      vim.filetype.add({ extension = { mdx = 'mdx' } })
      vim.treesitter.language.register('markdown', 'mdx')

      -- enable treesitter highlighting for any filetype with an installed parser;
      -- skip checkhealth (maps to vimdoc for headings, but uses regex syntax for OK/WARN/ERROR)
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
        callback = function(args)
          if args.match == 'checkhealth' then
            return
          end
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },
}
