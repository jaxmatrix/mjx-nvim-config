-- Python type checking.
--
-- basedpyright over pyright: same engine, but it ships the inlay hints and
-- semantic tokens pyright keeps behind the Pylance licence, and it is open
-- source. Drop-in compatible with pyright's settings schema.
--
-- The interpreter is resolved per project by lua/core/env.lua -- so a venv,
-- poetry env, uv env or conda env is picked up without any per-project config.

local env = require("core.env")

return {
  settings = {
    basedpyright = {
      -- ruff handles import organisation and style; pyright would fight it.
      disableOrganizeImports = true,
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly", -- "workspace" re-checks the world on every keystroke
        -- "recommended" flags every missing annotation in an untyped codebase,
        -- which buries the real errors. "standard" catches actual type bugs.
        typeCheckingMode = "standard",
        inlayHints = {
          variableTypes = true,
          functionReturnTypes = true,
          callArgumentNames = false,
        },
      },
    },
  },

  before_init = function(_, config)
    local root = config.root_dir
    local python = env.python()
    config.settings = config.settings or {}
    config.settings.python = vim.tbl_deep_extend("force", config.settings.python or {}, {
      pythonPath = python,
    })
    local venv = env.venv()
    if venv then
      config.settings.python.venvPath = vim.fs.dirname(venv)
      config.settings.python.venv = vim.fs.basename(venv)
    end
    vim.schedule(function()
      vim.notify(("basedpyright: %s"):format(python), vim.log.levels.DEBUG)
    end)
    _ = root
  end,
}
