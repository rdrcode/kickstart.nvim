-- Rust: rustaceanvim owns rust-analyzer.
--
-- rust-analyzer must NOT also be started via nvim-lspconfig / mason-lspconfig
-- (don't add `rust_analyzer` to kickstart's `servers` table or to Mason), or
-- two clients attach and fight over the cargo build lock.

-- Must be set before the plugin is loaded.
vim.g.rustaceanvim = {
  server = {
    -- rustup proxy: matches the active toolchain and honours
    -- rust-toolchain.toml. Absolute path because Mason prepends its own bin
    -- dir to PATH.
    cmd = { vim.fn.expand '~/.cargo/bin/rust-analyzer' },
    default_settings = {
      ['rust-analyzer'] = {
        check = {
          command = 'clippy',
          extraArgs = { '--no-deps' },
        },
        checkOnSave = true,
        procMacro = { enable = true },
        inlayHints = { enable = true },
      },
    },
  },
}

-- v9 requires Neovim >= 0.12. Read the CHANGELOG before raising the major.
-- The plugin is lazy by itself (it starts on Rust buffers only).
vim.pack.add { { src = 'https://github.com/mrcjkb/rustaceanvim', version = vim.version.range '9.*' } }
