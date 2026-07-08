return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)

      -- ── vtsls (Yarn PnP) ─────────────────────────────────────────────────
      -- before_init is used instead of on_new_config because LazyVim ≥11
      -- calls vim.lsp.config() directly, bypassing nvim-lspconfig's setup().
      -- Settings must be mutated in-place: client.settings is assigned by
      -- reference before before_init fires, so replacing config.settings with
      -- a new table (e.g. vim.tbl_deep_extend) leaves client.settings stale.
      opts.servers.vtsls = opts.servers.vtsls or {}
      opts.servers.vtsls.before_init = function(params, config)
        local root_dir = params.rootPath
        if not root_dir and params.rootUri then
          root_dir = vim.uri_to_fname(params.rootUri)
        end
        if not root_dir then
          return
        end

        local yarn_sdk = root_dir .. "/.yarn/sdks/typescript/lib"
        if vim.fn.isdirectory(yarn_sdk) ~= 1 then
          return
        end

        config.settings = config.settings or {}
        config.settings.typescript = config.settings.typescript or {}
        config.settings.typescript.tsdk = yarn_sdk

        config.settings.typescript.tsserver = config.settings.typescript.tsserver or {}
        config.settings.typescript.tsserver.maxTsServerMemory = 8192
        config.settings.typescript.tsserver.useSyntaxServer = "auto"
        config.settings.typescript.tsserver.watchOptions = {
          excludeDirectories = { "**/node_modules", "**/.yarn", "**/.sarif" },
          excludeFiles = { ".pnp.cjs" },
        }

        config.settings.javascript = config.settings.javascript or {}
        config.settings.javascript.tsserver = config.settings.javascript.tsserver or {}
        config.settings.javascript.tsserver.maxTsServerMemory = 8192
        config.settings.javascript.tsserver.useSyntaxServer = "auto"
        config.settings.javascript.tsserver.watchOptions = {
          excludeDirectories = { "**/node_modules", "**/.yarn", "**/.sarif" },
          excludeFiles = { ".pnp.cjs" },
        }
      end

      -- ── tsgo (Go-native, Yarn PnP) ───────────────────────────────────────
      -- Two things nvim-lspconfig's default tsgo definition gets wrong here:
      --   1. It looks for node_modules/.bin/tsgo, which doesn't exist under
      --      Yarn PnP. We point cmd at the SDK binary in .yarn/sdks instead.
      --   2. It spawns without a cwd. tsgo resolves Yarn PnP by finding
      --      .pnp.cjs relative to its working directory, so we MUST spawn
      --      with cwd = root_dir (the repo root). Without it, PnP workspace
      --      packages fail to resolve.
      opts.servers.tsgo = opts.servers.tsgo or {}
      opts.servers.tsgo.cmd = function(dispatchers, config)
        local root_dir = (config or {}).root_dir
        local spawn_params = root_dir and { cwd = root_dir } or nil
        local sdk_bin = root_dir and (root_dir .. "/.yarn/sdks/typescript-go/lib/tsgo")
        if sdk_bin and vim.fn.executable(sdk_bin) == 1 then
          return vim.lsp.rpc.start({ sdk_bin, "--lsp", "--stdio" }, dispatchers, spawn_params)
        end
        -- fallback to system tsgo
        return vim.lsp.rpc.start({ "tsgo", "--lsp", "--stdio" }, dispatchers, spawn_params)
      end
    end,
  },
}
