local icons = require('utils.icons')
local lualine_utils = require('utils.lualine')
local lazygit_utils = require('utils.lazygit')

require('mini.icons').setup()
require('mini.icons').mock_nvim_web_devicons()

-- Custom tabline (only shown when 2+ tabs are open)
require('utils.tabline').setup()
vim.o.showtabline = 1
vim.o.tabline = "%!v:lua.require('utils.tabline').render()"

require('snacks').setup({
  dashboard = { enabled = false },
  indent = { enabled = true },
  input = { enabled = true },
  scroll = { enabled = false },
  picker = {
    enabled = true,
    sources = {
      files = { hidden = true },
      grep = { hidden = true },
    },
    layouts = {
      default = { layout = { width = 0.9, height = 0.9 } },
    },
  },
  notifier = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  lazygit = {
    enabled = true,
    configure = true,
    config = {
      os = {
        edit = lazygit_utils.edit_command(),
        editAtLine = lazygit_utils.edit_command({ at_line = true }),
      },
    },
    theme = {
      activeBorderColor = { fg = 'WarningMsg', bold = true },
    },
  },
})

require('lualine').setup({
  options = {
    theme = lualine_utils.theme(),
    -- Keep per-window statuslines so every split shows its own file path natively
    globalstatus = false,
    disabled_filetypes = { statusline = { 'dashboard', 'alpha', 'ministarter', 'snacks_dashboard' } },
    refresh = {
      events = {
        'WinEnter',
        'BufEnter',
        'BufWritePost',
        'SessionLoadPost',
        'FileChangedShellPost',
        'VimResized',
        'Filetype',
        'CursorMoved',
        'CursorMovedI',
        'ModeChanged',
        'RecordingEnter',
        'RecordingLeave',
      },
    },
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch' },
    lualine_c = {
      lualine_utils.root_dir(),
      { 'filetype', icon_only = true, separator = '', padding = { left = 1, right = 0 } },
      {
        lualine_utils.pretty_path({
          length = 0,
          relative = 'cwd',
          modified_hl = 'LualineModified',
          directory_hl = '',
          filename_hl = 'LualineFilename',
          modified_sign = ' [+]',
          readonly_icon = ' 󰌾 ',
        }),
      },
    },
    lualine_x = {
      lualine_utils.macro_recording(),
      {
        'diagnostics',
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warn,
          info = icons.diagnostics.Info,
          hint = icons.diagnostics.Hint,
        },
      },
      {
        'diff',
        symbols = {
          added = icons.git.added,
          modified = icons.git.modified,
          removed = icons.git.removed,
        },
        source = function()
          local gitsigns = vim.b.gitsigns_status_dict
          if gitsigns then
            return {
              added = gitsigns.added,
              modified = gitsigns.changed,
              removed = gitsigns.removed,
            }
          end
        end,
      },
    },
    lualine_y = {
      { 'progress', separator = ' ', padding = { left = 1, right = 1 } },
    },
    lualine_z = {
      { 'location', padding = { left = 1, right = 1 } },
    },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {
      { 'filetype', icon_only = true, separator = '', padding = { left = 1, right = 0 } },
      { 'filename', path = 1 },
    },
    lualine_x = { 'location' },
    lualine_y = {},
    lualine_z = {},
  },
})

require('trouble').setup({})

require('codediff').setup({
  explorer = {
    width = 50,
    auto_open_on_cursor = true,
    view_mode = 'tree',
    line_stats = {
      enabled = true,
    },
  },
  diff = {
    compact = true,
    compact_context_lines = 8,
    compact_sync_folds = true,
  },
  keymaps = {
    view = {},
  },
})

-- Diagnostics: no inline virtual_text; show signs, underline, and floats on demand
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  virtual_text = false,
  severity_sort = true,
  float = {
    border = 'rounded',
    source = 'if_many',
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
      [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
      [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
      [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
    },
  },
})
