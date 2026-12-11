-- Run clippy instead of plain cargo check on save
---@type vim.lsp.Config
return {
  settings = {
    ['rust-analyzer'] = {
      check = { command = 'clippy' },
    },
  },
}
