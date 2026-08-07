-- Python linting (and, via conform, formatting).
--
-- ruff runs as a language server so diagnostics appear as you edit rather than
-- only on save. It is written in Rust and returns in single-digit milliseconds,
-- which is why there is no separate nvim-lint pass for Python.

local env = require("core.env")

return {
  init_options = {
    settings = {
      -- Respect the project's pyproject.toml / ruff.toml; only fall back to
      -- these when the project says nothing.
      lineLength = 100,
      fixAll = true,
      organizeImports = true,
      showSyntaxErrors = true,
    },
  },

  on_attach = function(client, _)
    -- basedpyright owns hover. Two servers answering the same request produces
    -- duplicated, half-empty popups.
    client.server_capabilities.hoverProvider = false
  end,

  before_init = function(_, config)
    -- Prefer the venv's ruff: it matches the version pinned in the project.
    local venv = env.venv()
    if venv then
      local candidate = venv .. "/bin/ruff"
      if vim.uv.fs_stat(candidate) then
        config.cmd = { candidate, "server" }
      end
    end
    config.init_options = config.init_options or {}
    config.init_options.settings = config.init_options.settings or {}
    config.init_options.settings.interpreter = { env.python() }
  end,
}
