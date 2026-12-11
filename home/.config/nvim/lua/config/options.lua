local o = vim.opt

-- Leader keys (must be set before mappings and plugins)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Line numbers (always relative in normal and insert modes)
o.number = true
o.relativenumber = true

-- Basic editor behavior
o.title = true
o.cursorline = true
o.wrap = false
o.scrolloff = 16
o.sidescrolloff = 8

-- Indentation
o.tabstop = 2
o.shiftwidth = 2
o.softtabstop = 2
o.expandtab = true
o.smartindent = true

-- Search
o.ignorecase = true
o.smartcase = true

-- Visual (keep default bottom cmdline and per-window statusline)
o.termguicolors = true
o.signcolumn = 'yes'
o.showmatch = true
o.matchtime = 2
o.completeopt = 'menuone,noinsert,noselect'
o.pumheight = 10
o.pumblend = 10
o.winborder = 'rounded'
o.laststatus = 2

-- Files and undo
o.writebackup = false
o.swapfile = false
o.undofile = true
o.updatetime = 300
o.timeoutlen = 500
o.ttimeoutlen = 0

-- Clipboard and path navigation
o.clipboard = 'unnamedplus'
o.path:append('**')
o.wildmode = 'longest:full,full'
o.wildignore:append({ '*/node_modules/*', '*.o', '*.obj', '*.pyc', '*.class', '*.jar' })

-- Diff filler
o.fillchars:append('diff:╱')

-- Treesitter folding (start unfolded)
o.foldmethod = 'expr'
o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
o.foldlevel = 99

-- Splits open naturally below and to the right
o.splitbelow = true
o.splitright = true
