-- Atom Just Black on top of isaias-alt/atom-one.nvim.
--
-- Ground truth is the installed VS Code extension, not the 2020 GitHub repo it
-- links to:
--   ~/.vscode/extensions/dereckdamphouse.atom-just-black-1.0.6/themes/AtomJustBlackTheme.json
--
-- atom-one.nvim's `onedark` variant follows modern Binaryify/OneDark-Pro and
-- includes LSP semanticTokenColors. Atom Just Black 1.0.6 is based on an older
-- Atom One Dark tokenColors table (with no semanticTokenColors) over #000000
-- UI chrome. Everything below overrides both the #000000 chrome and every
-- syntax/LSP/git group where Atom Just Black diverges from OneDark-Pro.
--
-- Every value below cites the VS Code `colors.*` / `tokenColors` scope it comes
-- from. 8-digit alpha colors are composited over #000000 with the same math VS
-- Code uses, so the rendered pixel matches.

local blend = require("atom-one.util").blend

local M = {}

local BG = "#000000"
local DARK_RED = "#BE5046" -- variable.interpolation, punctuation.section.embedded
local CSS_CONST_VAL = "#D17926" -- support.constant.property-value.css
local GIT_ADD = blend("#D1F797", 0xA1 / 0xFF, BG) -- gitDecoration.untrackedResourceForeground #d1f797a1
local GIT_CHANGE = "#AC9770" -- gitDecoration.modifiedResourceForeground
local GIT_DELETE = blend("#FF5370", 0x90 / 0xFF, BG) -- gitDecoration.deletedResourceForeground #ff537090

---@param c atom-one.Palette
function M.on_colors(c)
  -- Surfaces
  c.bg = BG -- editor.background
  c.bg_dark = BG -- sideBar.background, statusBar.background, tab backgrounds
  c.bg_popup = BG -- editorWidget / editorSuggestWidget / editorHoverWidget.background
  c.bg_statusline = BG -- statusBar.background
  c.bg_highlight = blend("#99BBFF", 0x0A / 0xFF, BG) -- editor.lineHighlightBackground #99BBFF0A
  c.bg_visual = "#3E4451" -- editor.selectionBackground
  -- editor.findMatchBackground is #000000 (invisible over the editor), so the
  -- highlight variant stands in for both search surfaces.
  c.bg_search = blend("#528BFF", 0x3D / 0xFF, BG) -- editor.findMatchHighlightBackground #528BFF3D
  c.whitespace = blend("#ABB2BF", 0x26 / 0xFF, BG) -- editorWhitespace.foreground #ABB2BF26
  -- Atom Just Black defines no wordHighlight colors; keep OneDark-Pro alphas
  -- re-composited over #000000 so LSP symbol references stay visible.
  c.word_highlight = blend("#D2E0FF", 0x2F / 0xFF, BG)
  c.word_highlight_strong = c.whitespace

  -- Borders: editorGroup.border is #00000030 and focusBorder is #000000, both
  -- invisible on a black editor, so borders fall back to the theme's visible
  -- widget border instead of reproducing the invisibility.
  c.border = "#3A3F4B" -- editorWidget.border
  c.border_highlight = "#3A3F4B" -- editorWidget.border (overrides OneDark-Pro #3e4452)

  -- Text
  c.fg = "#ABB2BF" -- editor.foreground
  c.fg_dark = "#9DA5B4" -- statusBar.foreground
  c.fg_gutter = "#636D83" -- editorLineNumber.foreground
  c.cursor = "#528BFF" -- editorCursor.foreground
  c.comment = "#5C6370" -- tokenColors: comment (pre-#7F848E One Dark Pro)
  c.gray = "#5C6370" -- tokenColors: markup.quote.markdown, comment markup.link
  c.error = "#E05252" -- invalid.illegal background (theme sets no editorError.foreground)

  -- The theme defines no delete/change backgrounds at all (only
  -- diffEditor.insertedTextBackground), so keep atom-one's tuned alphas and
  -- re-composite them on black.
  c.diff = {
    add = blend("#00809B", 0.35, BG),
    delete = blend("#9A353D", 0.42, BG),
    change = blend("#D19A66", 0.28, BG),
    text = blend("#61AFEF", 0.32, BG),
  }

  -- c.terminal is left as-is: Atom One Dark's 16 ANSI colors are the ones
  -- wezterm's atom-just-black.toml and herdr-app's theme also use.
end

---@param hl table
---@param c atom-one.Palette
function M.on_highlights(hl, c)
  -- Groups whose palette source is deliberately near-black in VS Code, but
  -- which nvim reuses for something that would become unreadable.
  hl.PmenuSel = { bg = "#2C313A" } -- editorSuggestWidget.selectedBackground
  hl.PmenuThumb = { bg = blend("#4E5666", 0x80 / 0xFF, BG) } -- scrollbarSlider.background
  hl.ColorColumn = { bg = blend("#ABB2BF", 0x26 / 0xFF, BG) } -- editorRuler.foreground

  -- Chrome the palette cannot reach without a dedicated field
  hl.TabLine = { fg = "#7D7D80", bg = BG } -- sideBar.foreground
  hl.TabLineFill = { bg = BG }
  hl.TabLineSel = { fg = "#D7DAE0", bg = BG } -- tab.activeForeground
  hl.WinSeparator = { fg = "#242323" } -- sideBar.border
  hl.VertSplit = { fg = "#242323" } -- sideBar.border (aligned with WinSeparator)
  -- Theme sets no editorBracketMatch.background; reuse editor.selectionBackground.
  hl.MatchParen = { fg = "#FFFFFF", bg = "#3E4451", bold = true }
  hl.Substitute = { fg = BG, bg = "#E06C75" }

  -- Git decorations (gitDecoration.*ResourceForeground)
  hl.Added = { fg = GIT_ADD }
  hl.Changed = { fg = GIT_CHANGE }
  hl.Removed = { fg = GIT_DELETE }
  hl.GitSignsAdd = { fg = GIT_ADD }
  hl.GitSignsChange = { fg = GIT_CHANGE }
  hl.GitSignsDelete = { fg = GIT_DELETE }

  -- Syntax overrides where Atom Just Black 1.0.6 differs from OneDark-Pro
  hl["@string.regexp"] = { fg = c.cyan } -- tokenColors: string.regexp #56B6C2
  hl["@punctuation.special"] = { fg = DARK_RED } -- variable.interpolation / punctuation.section.embedded #BE5046

  -- Variables and parameters
  hl["@variable.parameter"] = { fg = c.fg } -- tokenColors: variable.parameter #ABB2BF
  hl["@variable.parameter.python"] = { fg = c.orange } -- source.python variable.parameter / meta.function.parameters.python
  hl["@variable.parameter.elixir"] = { fg = c.orange, italic = true } -- source.elixir parameter.variable.function
  hl["@variable.javascript"] = { fg = c.fg } -- variable.other.{readwrite,object}.js
  hl["@variable.typescript"] = { fg = c.fg } -- variable.other.{readwrite,object}.ts
  hl["@variable.tsx"] = { fg = c.fg } -- variable.other.readwrite.tsx
  hl["@variable.jsx"] = { fg = c.fg }
  hl["@variable.c_sharp"] = { fg = c.fg } -- variable.other.{readwrite,object}.cs
  hl["@variable.builtin"] = { fg = c.red } -- no variable.language rule; falls back to bare variable #E06C75

  -- Operators: generic keyword.operator is #C678DD; JS/TS/TSX/Flow override to #56B6C2
  hl.Operator = { fg = c.magenta } -- tokenColors: keyword.operator #C678DD
  hl["@operator.javascript"] = { fg = c.cyan } -- source.js keyword.operator
  hl["@operator.typescript"] = { fg = c.cyan } -- source.ts keyword.operator
  hl["@operator.tsx"] = { fg = c.cyan } -- source.tsx keyword.operator
  hl["@operator.jsx"] = { fg = c.cyan }
  hl["@operator.c_sharp"] = { fg = c.fg } -- source.cs keyword.operator
  hl["@operator.elixir"] = { fg = c.orange } -- source.elixir keyword.operator
  hl["@keyword.conditional.ternary.javascript"] = { fg = c.cyan } -- source.js keyword.operator
  hl["@keyword.conditional.ternary.typescript"] = { fg = c.cyan } -- source.ts keyword.operator
  hl["@keyword.conditional.ternary.tsx"] = { fg = c.cyan } -- source.tsx keyword.operator
  hl["@keyword.conditional.ternary.jsx"] = { fg = c.cyan }

  -- Builtin / support types
  hl["@type.builtin"] = { fg = c.cyan } -- tokenColors: support.type #56B6C2
  hl["@type.builtin.go"] = { fg = c.magenta } -- source.go storage.type.string / storage.type.primitive
  hl["@type.builtin.c"] = { fg = c.magenta } -- storage.type.primitive
  hl["@type.builtin.cpp"] = { fg = c.magenta } -- storage.type.primitive
  hl["@type.builtin.java"] = { fg = c.yellow } -- source.java storage.type
  hl["@type.builtin.c_sharp"] = { fg = c.yellow } -- storage.type.cs
  hl["@type.rust"] = { fg = c.cyan } -- entity.name.type.rust

  -- Markdown (tokenColors: markup.* and [VSCODE-CUSTOM] Markdown *)
  hl["@markup.heading"] = { fg = c.red } -- entity.name.section.markdown (regular weight, not bold)
  hl["@markup.quote"] = { fg = c.gray, italic = true } -- markup.quote.markdown #5C6370 italic
  hl["@markup.raw.block"] = { fg = c.fg } -- markup.raw.block.markdown #ABB2BF
  hl["@markup.link"] = { fg = c.cyan } -- markup.link #56B6C2
  hl["@string.special.url"] = { fg = c.magenta, underline = true } -- markup.underline.link.markdown #C678DD

  -- LSP semantic tokens: Atom Just Black defines no semanticTokenColors, so
  -- align or clear OneDark-Pro-only entries so tokenColors / Treesitter win.
  hl["@lsp.type.macro"] = "Macro" -- entity.name.function #61AFEF
  hl["@lsp.type.lifetime"] = { fg = c.orange } -- entity.name.lifetime.rust #D19A66
  hl["@lsp.type.enumMember"] = {} -- not in Atom Just Black; defer to Treesitter
  hl["@lsp.typemod.method.defaultLibrary"] = "@function.method" -- support.function.any-method #61AFEF
  hl["@lsp.typemod.variable.defaultLibrary"] = { fg = c.red } -- support.variable* / support.type.object.module #E06C75
  hl["@lsp.typemod.property.readonly"] = {} -- not in Atom Just Black; defer to Treesitter

  -- Language-specific captures (CSS, JSON, JS/TS modules)
  hl["@property.css"] = { fg = c.fg } -- support.type.property-name #ABB2BF
  hl["@property.scss"] = { fg = c.fg } -- support.type.property-name #ABB2BF
  hl["@constant.css"] = { fg = CSS_CONST_VAL } -- support.constant.property-value.css #D17926
  hl["@string.special.css"] = { fg = c.cyan } -- constant.other.color #56B6C2
  hl["@boolean.json"] = { fg = c.cyan } -- constant.language.json #56B6C2
  hl["@constant.builtin.json"] = { fg = c.cyan } -- constant.language.json #56B6C2
  hl["@module.javascript"] = { fg = c.green } -- entity.name.type.module.js #98C379
  hl["@module.typescript"] = { fg = c.green } -- entity.name.type.module.ts #98C379
  hl["@module.tsx"] = { fg = c.green } -- entity.name.type.module.tsx #98C379
  hl["@module.jsx"] = { fg = c.green } -- entity.name.type.module.jsx #98C379
end

return M
