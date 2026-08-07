-- Formatting: conform.nvim, format-on-save.
--
-- Two things here matter for correctness:
--   1. Formatters resolve through env.node_bin(), so a repo's pinned prettier
--      wins over the global one. Otherwise you format differently than CI does.
--   2. prettierd (a persistent daemon) is preferred over prettier, which pays
--      ~300ms of Node startup on every single save.

local env = require("core.env")

-- Prefer biome when the project uses it -- it is ~20x faster than prettier.
local function web_formatter(bufnr)
  if env.has_config(bufnr, { "biome.json", "biome.jsonc" }) then
    return { "biome" }
  end
  return { "prettierd", "prettier", stop_after_first = true }
end

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "x" },
        desc = "Format buffer/selection",
      },
      {
        "<leader>uf",
        function()
          vim.g.disable_autoformat = not vim.g.disable_autoformat
          vim.notify("Format on save " .. (vim.g.disable_autoformat and "disabled" or "enabled"))
        end,
        desc = "Toggle format on save (global)",
      },
      {
        "<leader>uF",
        function()
          vim.b.disable_autoformat = not vim.b.disable_autoformat
          vim.notify("Format on save " .. (vim.b.disable_autoformat and "disabled" or "enabled") .. " (buffer)")
        end,
        desc = "Toggle format on save (buffer)",
      },
    },
    opts = {
      default_format_opts = { lsp_format = "fallback" },

      formatters_by_ft = {
        python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },

        javascript = web_formatter,
        javascriptreact = web_formatter,
        typescript = web_formatter,
        typescriptreact = web_formatter,
        json = web_formatter,
        jsonc = web_formatter,
        html = web_formatter,
        markdown = web_formatter,
        graphql = web_formatter,

        css = { "prettierd", "prettier", stop_after_first = true },
        scss = { "prettierd", "prettier", stop_after_first = true },
        sass = { "prettierd", "prettier", stop_after_first = true },
        less = { "prettierd", "prettier", stop_after_first = true },

        yaml = { "prettierd", "prettier", stop_after_first = true },

        c = { "clang_format" },
        cpp = { "clang_format" },
        objc = { "clang_format" },
        objcpp = { "clang_format" },
        cuda = { "clang_format" },

        rust = { "rustfmt" },
        go = { "goimports", "gofumpt" },
        lua = { "stylua" },
        toml = { "taplo" },

        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        fish = { "fish_indent" },

        ["_"] = { "trim_whitespace" }, -- anything with no formatter still gets tidied
      },

      formatters = {
        shfmt = { prepend_args = { "-i", "2", "-ci", "-bn" } },
        -- Route node tools through the project's node_modules when present.
        prettier = {
          command = function(_, ctx)
            return env.node_bin("prettier", ctx.buf)
          end,
        },
        prettierd = {
          command = function(_, ctx)
            return env.node_bin("prettierd", ctx.buf)
          end,
        },
        biome = {
          command = function(_, ctx)
            return env.node_bin("biome", ctx.buf)
          end,
        },
        -- Point ruff at the project interpreter so it reads the right config
        -- and target-version.
        ruff_format = {
          command = function(_, ctx)
            local venv = env.venv(ctx.buf)
            local candidate = venv and (venv .. "/bin/ruff")
            return (candidate and vim.uv.fs_stat(candidate)) and candidate or "ruff"
          end,
        },
      },

      format_on_save = function(bufnr)
        -- Escape hatches, checked in order of specificity.
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return
        end
        if vim.b[bufnr].bigfile then
          return
        end
        -- Never rewrite files you are only passing through.
        local bt = vim.bo[bufnr].buftype
        if bt ~= "" then
          return
        end
        local path = vim.api.nvim_buf_get_name(bufnr)
        for _, pat in ipairs({ "/node_modules/", "/%.venv/", "/site%-packages/", "/target/", "/vendor/" }) do
          if path:find(pat) then
            return
          end
        end

        return { timeout_ms = 1000, lsp_format = "fallback" }
      end,
    },
    init = function()
      -- Make :w! skip formatting, and route gq through conform.
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
  },
}
