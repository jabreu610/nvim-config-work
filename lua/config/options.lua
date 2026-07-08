-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Use the Go-native TypeScript language server (much faster startup).
-- Switch back to "vtsls" if you hit PnP resolution issues.
-- Yarn PnP workspace/alias resolution works as long as the tsgo process is
-- spawned with cwd = repo root so it can find .pnp.cjs — that's handled by
-- the tsgo cmd override in lua/plugins/typescript.lua.
vim.g.lazyvim_ts_lsp = "tsgo"
