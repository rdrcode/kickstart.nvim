-- Per-buffer inlay-hint toggle.
--
-- Kickstart's own <leader>th calls `vim.lsp.inlay_hint.enable()` without a
-- filter, which toggles globally. Pass `{ bufnr = bufnr }` (a table with a
-- key, not the list `{ bufnr }`) so only the current buffer changes.
vim.keymap.set('n', '<leader>uh', function()
  local bufnr = vim.api.nvim_get_current_buf()
  local current = vim.lsp.inlay_hint.is_enabled { bufnr = bufnr }
  vim.lsp.inlay_hint.enable(not current, { bufnr = bufnr })
end, { desc = '[U]I toggle Inlay [H]ints (buffer)' })
