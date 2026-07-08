# Neovim config

Built on the [LazyVim](https://github.com/LazyVim/LazyVim) starter template. This
README documents **only what differs from the stock starter** — everything else
behaves as vanilla LazyVim.

## TypeScript: tsgo instead of vtsls (Yarn PnP)

The default TS language server is switched from `vtsls` to
[`tsgo`](https://github.com/microsoft/typescript-go) (the Go-native TypeScript
language server) for much faster startup.

- **`lua/config/options.lua`** — sets `vim.g.lazyvim_ts_lsp = "tsgo"`. Flip it
  back to `"vtsls"` to revert.
- **`lua/config/lazy.lua`** — imports the `lazyvim.plugins.extras.lang.typescript`
  extra so the TS toolchain is set up.
- **`lua/plugins/typescript.lua`** — configures both servers for **Yarn PnP**
  repos (where there's no `node_modules/.bin`):
  - **vtsls** (`before_init`): points `tsdk` at the PnP TypeScript SDK
    (`.yarn/sdks/typescript/lib`), raises `maxTsServerMemory`, and narrows file
    watching. Settings are mutated in place because LazyVim assigns
    `client.settings` by reference before `before_init` runs.
  - **tsgo** (`cmd` override): points at the PnP SDK binary
    (`.yarn/sdks/typescript-go/lib/tsgo`) and — critically — spawns it with
    `cwd = root_dir` so tsgo can find `.pnp.cjs` and resolve PnP workspace
    packages. Falls back to a system `tsgo` on `$PATH` if the SDK binary isn't
    present.

Both servers are configured; only the one selected by `lazyvim_ts_lsp` is
enabled at a time.

## Dashboard

- **`lua/plugins/snacks.lua`** — custom ASCII-art header for the Snacks
  dashboard. Cosmetic only.
