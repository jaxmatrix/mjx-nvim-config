-- Language-specific plugins. Every one is gated on `ft`, so opening a Python
-- file never touches any of the Rust machinery, and vice versa.

return {
  -- Rust. rustaceanvim owns rust_analyzer entirely -- it must NOT also be
  -- enabled through vim.lsp.enable(), which is why lua/plugins/lsp.lua leaves
  -- rust_analyzer out of its server list.
  {
    "mrcjkb/rustaceanvim",
    version = "^6",
    -- Must be `lazy = false` with NO `ft` key. rustaceanvim lazy-loads itself
    -- through its own ftplugin/rust.lua; adding `ft` makes lazy.nvim defer the
    -- plugin, that ftplugin never gets sourced, and rust-analyzer silently
    -- never attaches.
    lazy = false,
    init = function()
      vim.g.rustaceanvim = {
        server = {
          -- rust-analyzer is already on $PATH via rustup; no Mason copy needed.
          default_settings = {
            ["rust-analyzer"] = {
              cargo = {
                allFeatures = true,
                loadOutDirsFromCheck = true,
                buildScripts = { enable = true },
              },
              -- Clippy on save is where Rust "linting" actually comes from.
              checkOnSave = true,
              check = { command = "clippy", extraArgs = { "--no-deps" } },
              procMacro = { enable = true },
              files = {
                excludeDirs = { ".direnv", ".git", "target", "node_modules" },
              },
              inlayHints = {
                bindingModeHints = { enable = false },
                closureReturnTypeHints = { enable = "never" },
                lifetimeElisionHints = { enable = "never" },
              },
            },
          },
        },
        tools = {
          float_win_config = { border = "rounded" },
        },
      }
    end,
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "rust",
        group = vim.api.nvim_create_augroup("rustacean_keys", { clear = true }),
        callback = function(ev)
          local function map(lhs, action, desc)
            vim.keymap.set("n", lhs, function()
              vim.cmd.RustLsp(action)
            end, { buffer = ev.buf, desc = "Rust: " .. desc })
          end
          map("<leader>cR", "runnables", "Runnables")
          map("<leader>cE", "expandMacro", "Expand macro")
          map("<leader>cP", "parentModule", "Parent module")
          map("<leader>cJ", "joinLines", "Join lines")
          -- rustaceanvim's code action grouping is better than the generic one.
          vim.keymap.set("n", "<leader>ca", function()
            vim.cmd.RustLsp("codeAction")
          end, { buffer = ev.buf, desc = "Rust: Code action" })
          vim.keymap.set("n", "K", function()
            vim.cmd.RustLsp({ "hover", "actions" })
          end, { buffer = ev.buf, desc = "Rust: Hover actions" })
        end,
      })
    end,
  },

  -- Cargo.toml: version completion, upgrade hints, docs.rs links.
  {
    "saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      completion = { crates = { enabled = true } },
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },

  -- JSON/YAML schemas: autocompletion and validation for package.json,
  -- tsconfig, docker-compose, GitHub Actions, k8s manifests, and so on.
  -- Consumed by lsp/jsonls.lua and lsp/yamlls.lua.
  { "b0o/SchemaStore.nvim", lazy = true, version = false },
}
