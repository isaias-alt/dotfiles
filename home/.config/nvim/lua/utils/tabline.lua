local M = {}

local SOLID_LEFT_ARROW = '' -- nf-ple-lower_right_triangle (U+e0ba)
local SOLID_RIGHT_ARROW = '' -- nf-ple-lower_left_triangle (U+e0b8)
local MAX_NAME_LENGTH = 20
local TRUNCATE_TO = 17

--- Setup highlight groups for the tabline using One Dark Pro Max palette
function M.setup()
  local ok, palette = pcall(require, 'one-dark-pro-max.palette')
  if not ok then
    palette = {
      base00 = '#080808',
      base02 = '#222222',
      base03 = '#7F838C',
      base06 = '#6AB8F7',
      base09 = '#cccccc',
    }
  end

  vim.api.nvim_set_hl(0, 'TabLineActive', {
    fg = palette.base00,
    bg = palette.base06,
    bold = true,
  })

  vim.api.nvim_set_hl(0, 'TabLineInactive', {
    fg = palette.base03,
    bg = palette.base02,
  })

  vim.api.nvim_set_hl(0, 'TabLineSepActive', {
    fg = palette.base06,
    bg = palette.base00,
  })

  vim.api.nvim_set_hl(0, 'TabLineSepInactive', {
    fg = palette.base02,
    bg = palette.base00,
  })

  vim.api.nvim_set_hl(0, 'TabLineFill', {
    bg = palette.base00,
  })
end

---@param filename string
---@return string icon, string hl
local function get_icon(filename)
  if _G.MiniIcons and _G.MiniIcons.get then
    return _G.MiniIcons.get('file', filename)
  end
  return '', 'Normal'
end

---@param bufnr number
---@return string name, string icon
local function get_buf_info(bufnr)
  local bufname = vim.api.nvim_buf_get_name(bufnr)
  local buftype = vim.bo[bufnr].buftype
  local filetype = vim.bo[bufnr].filetype

  if buftype == 'terminal' then
    return '[Terminal]', ''
  end

  if filetype == 'oil' then
    local dir = bufname:gsub('^oil://', '')
    dir = vim.fn.fnamemodify(dir, ':~')
    if #dir > MAX_NAME_LENGTH then
      dir = '…' .. dir:sub(-TRUNCATE_TO)
    end
    return dir, ''
  end

  if bufname == '' then
    return '[No Name]', ''
  end

  local filename = vim.fn.fnamemodify(bufname, ':t')
  local icon = get_icon(filename)

  if #filename > MAX_NAME_LENGTH then
    filename = filename:sub(1, TRUNCATE_TO) .. '…'
  end

  return filename, icon
end

---@param tabnr number
---@param is_active boolean
---@return string
local function render_tab(tabnr, is_active)
  local buflist = vim.fn.tabpagebuflist(tabnr)
  local winnr = vim.fn.tabpagewinnr(tabnr)
  local bufnr = buflist[winnr]

  if not bufnr then
    return ''
  end

  local filename, icon = get_buf_info(bufnr)
  local modified = vim.bo[bufnr].modified

  local prefix = modified and '   [+] ' or '   '
  local icon_part = icon ~= '' and (icon .. ' ') or ''
  local title = prefix .. icon_part .. filename .. '   '

  local tab_hl = is_active and '%#TabLineActive#' or '%#TabLineInactive#'
  local sep_hl = is_active and '%#TabLineSepActive#' or '%#TabLineSepInactive#'

  return string.format(
    '%%%dT%s%s%s%s%s%s%%T',
    tabnr,
    sep_hl,
    SOLID_LEFT_ARROW,
    tab_hl,
    title,
    sep_hl,
    SOLID_RIGHT_ARROW
  )
end

---@return string
function M.render()
  local ok, result = pcall(function()
    local parts = {}
    local current_tab = vim.fn.tabpagenr()
    local tab_count = vim.fn.tabpagenr('$')

    for tabnr = 1, tab_count do
      parts[#parts + 1] = render_tab(tabnr, tabnr == current_tab)
    end

    return table.concat(parts) .. '%#TabLineFill#'
  end)

  if not ok then
    return '%#TabLineFill#'
  end
  return result
end

return M
