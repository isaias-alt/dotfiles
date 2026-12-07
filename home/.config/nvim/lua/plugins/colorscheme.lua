return {
  {
    'Kopihue/one-dark-pro-max',
    name = 'one-dark-pro-max',
    lazy = false,
    priority = 1000,
    config = function()
      local palette = require('one-dark-pro-max.palette')
      -- This repo ships no colors/*.lua file; setup() applies highlights directly.
      require('one-dark-pro-max').setup({
        transparency = false,
        bold = false,
        italic = false,
      })
      -- Match NeoTreeDirectoryName (base10 #E15687) for Telescope, Snacks, and netrw,
      -- and fill in Markdown @markup.* groups (upstream omits them, so Neovim falls
      -- back to yellow Special for quotes/lists/code and uncolored defaults for headings/links).
      local overrides = {
        Directory = { fg = palette.base10 },
        Title = { fg = palette.base10 },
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
    end,
  },
  {
    'isaias-alt/atom-one.nvim',
    lazy = true,
    config = function()
      local just_black = require('atom_just_black')

      -- Atom One Dark syntax colors with the Just Black (#000000) UI chrome
      -- ported from the VS Code extension; see lua/atom_just_black.lua for the
      -- per-color ground truth.
      require('atom-one').setup({
        variant = 'onedark',
        -- The theme already paints #000000, which is exactly what wezterm has,
        -- so there is no double-blend to avoid: keep the explicit background.
        transparent = false,
        on_colors = just_black.on_colors,
        on_highlights = just_black.on_highlights,
      })
    end,
  },
  {
    'craftzdog/solarized-osaka.nvim',
    lazy = true,
    config = function()
      require('solarized-osaka').setup({
        transparent = true,
      })
    end,
  },
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = true,
    config = function()
      require('catppuccin').setup({
        flavour = 'macchiato',
        transparent_background = true,
      })
    end,
  },
  {
    'sainnhe/sonokai',
    lazy = true,
    config = function()
      vim.g.sonokai_style = 'default'
      vim.cmd.colorscheme('sonokai')
    end,
  },
  {
    'folke/tokyonight.nvim',
    lazy = true,
    config = function()
      require('tokyonight').setup({
        style = 'night',
        transparent = true,
      })
    end,
  },
  {
    'olimorris/onedarkpro.nvim',
    lazy = true,
    config = function()
      require('onedarkpro').setup({
        theme = 'onedark_dark',
      })
    end,
  },
  {
    'rose-pine/neovim',
    lazy = true,
    name = 'rose-pine',
    config = function()
      require('rose-pine').setup({
        dark_variant = 'moon',
        dim_inactive_windows = false,
        extend_background_behind_borders = false,
        styles = {
          italic = false,
        },
      })

      -- Make the dimmed directory path in the Snacks picker readable
      local palette = require('rose-pine.palette')
      vim.api.nvim_set_hl(0, 'SnacksPickerDir', { fg = palette.subtle })
    end,
  },
}
