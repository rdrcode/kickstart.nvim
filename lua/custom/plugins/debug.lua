-- Debugging with nvim-dap + codelldb (Mason) for Rust and C/C++.
--
-- Adapted from lua/kickstart/plugins/debug.lua, minus the Go bits and
-- mason-nvim-dap: adapters are configured explicitly here, so nothing
-- auto-configures a second one behind our back.
--
-- Rust: rustaceanvim finds Mason's codelldb by itself. Use
--   :RustLsp debuggables   (or F5, which offers the same targets)
-- C/C++: build with -g (e.g. `make CFLAGS='-g -O0'`), then F5 and pick the
--   executable (prompt starts in ./build/bin/, the repo's Makefile layout).

vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/rcarriga/nvim-dap-ui',
  'https://github.com/nvim-neotest/nvim-nio',
}

local dap = require 'dap'
local dapui = require 'dapui'

vim.keymap.set('n', '<F5>', function() dap.continue() end, { desc = 'Debug: Start/Continue' })
vim.keymap.set('n', '<F1>', function() dap.step_into() end, { desc = 'Debug: Step Into' })
vim.keymap.set('n', '<F2>', function() dap.step_over() end, { desc = 'Debug: Step Over' })
vim.keymap.set('n', '<F3>', function() dap.step_out() end, { desc = 'Debug: Step Out' })
vim.keymap.set('n', '<F7>', function() dapui.toggle() end, { desc = 'Debug: See last session result.' })
vim.keymap.set('n', '<leader>b', function() dap.toggle_breakpoint() end, { desc = 'Debug: Toggle Breakpoint' })
vim.keymap.set('n', '<leader>B', function() dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, { desc = 'Debug: Set Breakpoint' })

-- macOS: codelldb's bundled LLDB has no `debugserver` and doesn't find the
-- Command Line Tools' copy (not reachable via xcrun either), so launches fail
-- with "could not find 'debugserver'". Point LLDB at the CLT binary; spawned
-- adapters (ours and rustaceanvim's) inherit Neovim's environment.
local clt_debugserver = '/Library/Developer/CommandLineTools/Library/PrivateFrameworks/LLDB.framework/Versions/A/Resources/debugserver'
if vim.fn.has 'mac' == 1 and not vim.env.LLDB_DEBUGSERVER_PATH and vim.uv.fs_stat(clt_debugserver) then
  vim.env.LLDB_DEBUGSERVER_PATH = clt_debugserver
end

-- codelldb from Mason (installed via mason-tool-installer in init.lua).
-- Absolute path: one source per tool.
dap.adapters.codelldb = {
  type = 'executable',
  command = vim.fn.stdpath 'data' .. '/mason/bin/codelldb',
}

dap.configurations.c = {
  {
    name = 'Launch executable (codelldb)',
    type = 'codelldb',
    request = 'launch',
    program = function() return vim.fn.input('Executable: ', vim.fn.getcwd() .. '/build/bin/', 'file') end,
    args = function()
      local a = vim.fn.input 'Arguments: '
      return a == '' and {} or vim.split(a, ' +', { trimempty = true })
    end,
    cwd = '${workspaceFolder}',
    stopOnEntry = false,
  },
}
dap.configurations.cpp = dap.configurations.c
-- No dap.configurations.rust: rustaceanvim supplies them from cargo targets.

---@diagnostic disable-next-line: missing-fields
dapui.setup {
  icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
  ---@diagnostic disable-next-line: missing-fields
  controls = {
    icons = {
      pause = '⏸',
      play = '▶',
      step_into = '⏎',
      step_over = '⏭',
      step_out = '⏮',
      step_back = 'b',
      run_last = '▶▶',
      terminate = '⏹',
      disconnect = '⏏',
    },
  },
}

dap.listeners.after.event_initialized['dapui_config'] = dapui.open
dap.listeners.before.event_terminated['dapui_config'] = dapui.close
dap.listeners.before.event_exited['dapui_config'] = dapui.close
