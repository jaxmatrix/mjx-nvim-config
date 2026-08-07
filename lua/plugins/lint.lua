-- Linting: nvim-lint, for the diagnostics no language server produces.
--
-- Triggers on BufWritePost and InsertLeave only. Never on TextChanged -- that
-- spawns a linter subprocess on every keystroke and is a classic cause of the
-- editor feeling laggy on large files.
--
-- Linters that need project config (eslint, stylelint) are gated on that config
-- existing, so they never fire -- and never error -- in a repo that does not
-- use them.

local env = require("core.env")

return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    keys = {
      {
        "<leader>cl",
        function()
          require("lint").try_lint()
        end,
        desc = "Lint buffer now",
      },
    },
    config = function()
      local lint = require("lint")

      lint.linters_by_ft = {
        dockerfile = { "hadolint" },
        yaml = { "yamllint" },
        sh = { "shellcheck" },
        bash = { "shellcheck" },
        fish = { "fish" },
        go = { "golangcilint" },
        -- python: ruff runs as a language server, no separate lint pass needed
        -- rust: clippy comes through rust-analyzer
        -- lua: lua_ls covers it
        -- c/cpp: clang-tidy runs inside clangd
      }

      -- Optional, config-gated linters. Keyed by filetype -> list of
      -- { linter, config files that must be present }.
      local conditional = {
        javascript = { { "eslint_d", { "eslint.config.js", "eslint.config.mjs", ".eslintrc.json", ".eslintrc.js" } } },
        javascriptreact = {
          { "eslint_d", { "eslint.config.js", "eslint.config.mjs", ".eslintrc.json", ".eslintrc.js" } },
        },
        typescript = { { "eslint_d", { "eslint.config.js", "eslint.config.mjs", ".eslintrc.json", ".eslintrc.js" } } },
        typescriptreact = {
          { "eslint_d", { "eslint.config.js", "eslint.config.mjs", ".eslintrc.json", ".eslintrc.js" } },
        },
        css = { { "stylelint", { ".stylelintrc", ".stylelintrc.json", ".stylelintrc.js", "stylelint.config.js" } } },
        scss = { { "stylelint", { ".stylelintrc", ".stylelintrc.json", ".stylelintrc.js", "stylelint.config.js" } } },
      }

      -- Route node linters through the project's node_modules.
      for _, name in ipairs({ "eslint_d", "stylelint" }) do
        local linter = lint.linters[name]
        if type(linter) == "table" then
          linter.cmd = function()
            return env.node_bin(name)
          end
        end
      end

      -- yamllint is noisy about line length by default; relax that one rule.
      if type(lint.linters.yamllint) == "table" then
        lint.linters.yamllint.args = vim.list_extend(
          vim.deepcopy(lint.linters.yamllint.args or {}),
          { "-d", "{extends: default, rules: {line-length: disable, document-start: disable}}" }
        )
      end

      local function run_lint()
        local buf = vim.api.nvim_get_current_buf()
        if vim.b[buf].bigfile or vim.bo[buf].buftype ~= "" then
          return
        end

        local ft = vim.bo[buf].filetype
        local names = vim.list_extend({}, lint.linters_by_ft[ft] or {})

        for _, entry in ipairs(conditional[ft] or {}) do
          if env.has_config(buf, entry[2]) then
            table.insert(names, entry[1])
          end
        end

        -- Drop anything that is not actually installed rather than showing an
        -- error notification on every save.
        names = vim.tbl_filter(function(name)
          local linter = lint.linters[name]
          if not linter then
            return false
          end
          local cmd = type(linter) == "table" and linter.cmd or nil
          cmd = type(cmd) == "function" and cmd() or cmd
          return cmd == nil or vim.fn.executable(cmd) == 1
        end, names)

        if #names > 0 then
          lint.try_lint(names)
        end
      end

      local group = vim.api.nvim_create_augroup("nvim_lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        group = group,
        callback = function()
          -- Debounce: InsertLeave can fire in bursts.
          vim.defer_fn(run_lint, 100)
        end,
      })
    end,
  },
}
