local palette = require('one-dark-pro-max.palette')

-- This repo ships no colors/*.lua file; setup() applies highlights directly.
require('one-dark-pro-max').setup({
  transparency = false,
  bold = false,
  italic = false,
})

-- Match Directory/Title with base10 (#E15687), add missing Markdown @markup.*
-- groups, and define clean statusline filename highlights for lualine.
local overrides = {
  Directory = { fg = palette.base10 },
  Title = { fg = palette.base10 },
  LineNr = { fg = '#60636b' },
  LineNrAbove = { fg = '#60636b' },
  LineNrBelow = { fg = '#60636b' },
  LualineFilename = { fg = palette.base09, bg = palette.base01, bold = true },
  LualineModified = { fg = palette.base08, bg = palette.base01, bold = true },
  ['@markup.heading'] = { fg = palette.base10 },
  ['@markup.strong'] = { fg = palette.base07, bold = true },
  ['@markup.italic'] = { fg = palette.base05, italic = true },
  ['@markup.strikethrough'] = { fg = palette.base03, strikethrough = true },
  ['@markup.quote'] = { fg = palette.base03, italic = true },
  ['@markup.raw'] = { fg = palette.base04 },
  ['@markup.raw.markdown_inline'] = { fg = palette.base04 },
  ['@markup.raw.block'] = { fg = palette.base09 },
  ['@markup.link'] = { fg = palette.base11 },
  ['@markup.link.label'] = { fg = palette.base06 },
  ['@markup.link.url'] = { fg = palette.base05, underline = true },
  ['@string.special.url'] = { fg = palette.base05, underline = true },
  ['@markup.list'] = { fg = palette.base10 },
  ['@markup.list.checked'] = { fg = palette.base04 },
  ['@markup.list.unchecked'] = { fg = palette.base03 },
  ['@punctuation.special.markdown'] = { fg = palette.base03 },
}

for group, spec in pairs(overrides) do
  vim.api.nvim_set_hl(0, group, spec)
end

vim.g.colors_name = 'one-dark-pro-max'
