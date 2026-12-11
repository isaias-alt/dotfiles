local keymap = vim.keymap

local function map(entries)
  for _, entry in ipairs(entries) do
    local lhs = entry[1]
    local rhs = entry[2]
    local mode = entry.mode or 'n'
    local opts = {
      desc = entry.desc,
      silent = entry.silent ~= false,
      noremap = entry.noremap ~= false,
      expr = entry.expr,
      nowait = entry.nowait,
      buffer = entry.buffer,
    }
    keymap.set(mode, lhs, rhs, opts)
  end
end

local Snacks = require('snacks')

-- Oil (preserves <leader>e)
map({
  {
    '<leader>e',
    function()
      require('oil').open_float(nil, { preview = {} })
    end,
    desc = 'File explorer (Oil float)',
  },
})

-- Snacks pickers & navigation (preserves <leader>f, <leader>s, <leader>b, <leader>g)
map({
  { '<leader>f', Snacks.picker.files, desc = 'Find files' },
  { '<leader>s', Snacks.picker.grep, desc = 'Search text (grep)' },
  {
    '<leader>b',
    function()
      Snacks.picker.buffers({
        confirm = function(picker, item)
          picker:close()
          if not item then
            return
          end
          -- Jump to an already-open window/tab showing this buffer instead of duplicating it
          vim.schedule(function()
            for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
              for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
                if vim.api.nvim_win_get_buf(win) == item.buf then
                  vim.api.nvim_set_current_tabpage(tab)
                  vim.api.nvim_set_current_win(win)
                  return
                end
              end
            end
            vim.api.nvim_set_current_buf(item.buf)
          end)
        end,
      })
    end,
    desc = 'Buffers (smart jump)',
  },
  {
    '<leader>g',
    function()
      require('utils.lazygit').open()
    end,
    desc = 'LazyGit',
  },
  { '<leader>?', Snacks.picker.keymaps, desc = 'Keymaps' },
  { '<leader>pd', Snacks.picker.diagnostics, desc = 'Diagnostics picker' },
  { '<leader>pr', Snacks.picker.resume, desc = 'Resume picker' },
  { '<leader>pn', Snacks.picker.notifications, desc = 'Notifications' },
  {
    '<leader>pt',
    function()
      require('todo-comments.snacks').pick()
    end,
    desc = 'Search TODOs',
  },
  { '<leader>ph', Snacks.picker.git_diff, desc = 'Git diff hunks' },
  {
    ']]',
    function()
      Snacks.words.jump(vim.v.count1)
    end,
    desc = 'Next reference',
    mode = { 'n', 't' },
  },
  {
    '[[',
    function()
      Snacks.words.jump(-vim.v.count1)
    end,
    desc = 'Previous reference',
    mode = { 'n', 't' },
  },
})

-- LSP & diagnostics (preserves gd and <leader>a)
map({
  {
    'gd',
    function()
      Snacks.picker.lsp_definitions({ jump = { reuse_win = false } })
    end,
    desc = 'Goto definition',
  },
  { 'gD', Snacks.picker.lsp_declarations, desc = 'Goto declaration' },
  { 'gy', Snacks.picker.lsp_type_definitions, desc = 'Goto type definition' },
  { 'gr', Snacks.picker.lsp_references, desc = 'LSP references' },
  { 'gI', vim.lsp.buf.implementation, desc = 'Goto implementation' },
  { 'K', vim.lsp.buf.hover, desc = 'Hover documentation' },
  { 'gK', vim.lsp.buf.signature_help, desc = 'Signature help' },
  { '<C-k>', vim.lsp.buf.signature_help, desc = 'Signature help', mode = 'i' },
  { '<leader>a', vim.lsp.buf.code_action, desc = 'Code action', mode = { 'n', 'x' } },
  { '<leader>cr', vim.lsp.buf.rename, desc = 'Rename symbol' },
  { '<leader>cR', Snacks.rename.rename_file, desc = 'Rename file' },
  { '<leader>cl', Snacks.picker.lsp_config, desc = 'LSP info' },
  {
    '<leader>cf',
    function()
      require('conform').format()
    end,
    desc = 'Format buffer',
    mode = { 'n', 'x' },
  },
  {
    '<leader>cd',
    function()
      vim.diagnostic.open_float()
    end,
    desc = 'Line diagnostics float',
  },
  {
    ']d',
    function()
      vim.diagnostic.jump({ count = 1, float = true })
    end,
    desc = 'Next diagnostic (float)',
  },
  {
    '[d',
    function()
      vim.diagnostic.jump({ count = -1, float = true })
    end,
    desc = 'Previous diagnostic (float)',
  },
})

-- Trouble
map({
  { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
  { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer diagnostics (Trouble)' },
})

-- Gitsigns & Gitlinker (under <leader>h so <leader>g stays instant)
map({
  {
    '<leader>hb',
    function()
      require('gitsigns').blame_line()
    end,
    desc = 'Blame current line',
  },
  {
    '<leader>hB',
    function()
      require('gitsigns').blame()
    end,
    desc = 'Blame buffer',
  },
  {
    '<leader>ho',
    function()
      local async = require('gitsigns.async')
      local cache = require('gitsigns.cache').cache

      async.run(function()
        local bufnr = vim.api.nvim_get_current_buf()
        local lnum = vim.api.nvim_win_get_cursor(0)[1]
        local bcache = cache[bufnr]
        if not bcache then
          return
        end

        bcache:get_blame(lnum)
        local blame = bcache.blame
        if not blame or not blame.entries or not blame.entries[lnum] then
          return
        end

        local info = blame.entries[lnum]
        local sha = info.commit.sha

        if tonumber('0x' .. sha:sub(1, 8)) == 0 then
          vim.notify('Line not committed yet', vim.log.levels.WARN)
          return
        end

        vim.cmd.tabnew()
        require('gitsigns.actions.diffthis').show(bufnr, sha, info.filename)
        async.schedule()
        pcall(vim.api.nvim_win_set_cursor, 0, { info.orig_lnum or lnum, 0 })
      end)
    end,
    desc = 'Open file from blamed commit',
  },
  {
    '<leader>hs',
    function()
      require('gitsigns').stage_hunk()
    end,
    desc = 'Stage hunk',
  },
  {
    '<leader>hS',
    function()
      local gs = require('gitsigns')
      if #(gs.get_hunks() or {}) > 0 then
        gs.stage_buffer()
      else
        gs.reset_buffer_index()
      end
    end,
    desc = 'Toggle stage buffer',
  },
  {
    '<leader>hr',
    function()
      require('gitsigns').reset_hunk()
    end,
    desc = 'Reset hunk',
  },
  { '<leader>hl', '<cmd>GitLink<cr>', desc = 'Copy Git permalink', mode = { 'n', 'v' } },
})

-- Diff tools (CodeDiff + MiniDiff)
map({
  { '<leader>dv', '<cmd>CodeDiff<cr>', desc = 'Toggle CodeDiff' },
  { '<leader>dh', '<cmd>CodeDiff history %<cr>', desc = 'File history (current file)' },
  { '<leader>dH', '<cmd>CodeDiff history<cr>', desc = 'File history (repo)' },
  {
    '<leader>do',
    function()
      require('mini.diff').toggle_overlay()
    end,
    desc = 'Toggle MiniDiff overlay',
  },
})
