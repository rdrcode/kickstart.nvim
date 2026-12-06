-- C / C++: clangd from the Xcode Command Line Tools (/usr/bin/clangd).
--
-- Deliberately NOT in kickstart's `servers` table, so Mason never installs a
-- second clangd. Formatting goes through clangd's built-in clang-format
-- (conform's `lsp_format = 'fallback'`), honouring a project .clang-format.
--
-- Makefile projects need a compilation database: `bear -- make`.
vim.lsp.config('clangd', {
  cmd = {
    '/usr/bin/clangd',
    '--background-index',
    '--clang-tidy',
    '--header-insertion=never',
    '--completion-style=detailed',
  },
})
vim.lsp.enable 'clangd'
