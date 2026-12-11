-- Temporary workarounds for upstream Neovim bugs. Remove once fixed upstream.

-- Workaround for neovim/neovim#40290: treesitter folding refreshes every
-- tracked buffer on `foldminlines` changes without validating buffer ids,
-- which crashes codediff compact mode after a diff buffer is wiped.
require('vim.treesitter._fold')
for _, au in ipairs(vim.api.nvim_get_autocmds({ event = 'OptionSet' })) do
  if au.desc == 'Refresh treesitter folds' then
    vim.api.nvim_del_autocmd(au.id)
  end
end
