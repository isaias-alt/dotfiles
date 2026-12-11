local keymap = vim.keymap
local opts = { noremap = true, silent = true }

-- Select all
keymap.set('n', '<C-a>', 'ggVG', { desc = 'Select all' })

-- Pasting over a visual selection does not clobber the register
vim.cmd([[xnoremap <expr> p 'pgv"'.v:register.'y']])

-- Insert mode: Option+Left/Right jump words
keymap.set('i', '<M-Left>', '<C-Left>', { desc = 'Word back' })
keymap.set('i', '<M-Right>', '<C-Right>', { desc = 'Word forward' })

-- Splits (mirrors Herdr layout without overriding `s`)
keymap.set('n', '<leader>-', '<cmd>split<cr>', { desc = 'Split horizontal' })
keymap.set('n', '<leader>v', '<cmd>vsplit<cr>', { desc = 'Split vertical' })
keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Focus left split' })
keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Focus lower split' })
keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Focus upper split' })
keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Focus right split' })

-- Tabs
keymap.set('n', '<leader>tn', '<cmd>tabnew<cr>', { desc = 'New tab' })
keymap.set('n', '<leader>tc', '<cmd>tabclose<cr>', { desc = 'Close tab' })
keymap.set('n', '<Tab>', '<cmd>tabnext<cr>', vim.tbl_extend('force', opts, { desc = 'Next tab' }))
keymap.set('n', '<S-Tab>', '<cmd>tabprev<cr>', vim.tbl_extend('force', opts, { desc = 'Previous tab' }))

-- Editor utilities
keymap.set('n', '<leader>yf', function()
  require('utils.editor').yank_relative_path_with_line()
end, { desc = 'Yank relative path with line' })

keymap.set('n', '<leader>yp', function()
  require('utils.editor').yank_absolute_path_with_line()
end, { desc = 'Yank absolute path with line' })

keymap.set('v', '<leader>cc', ':<C-u>lua require("utils.editor").copy_as_codeblock()<CR>', { desc = 'Copy selection as codeblock' })

keymap.set('n', '<leader>j', function()
  require('utils.editor').open_package_json()
end, { desc = 'Open package.json in float' })

keymap.set('n', '<leader>qb', function()
  require('utils.editor').delete_hidden_buffers()
end, { desc = 'Delete hidden buffers' })
