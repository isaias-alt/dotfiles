-- Include files behind the `eval` build tag (vexillum internal/tribunal/eval_test.go)
---@type vim.lsp.Config
return {
  settings = {
    gopls = {
      buildFlags = { '-tags=eval' },
    },
  },
}
