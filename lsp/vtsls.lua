-- TypeScript / JavaScript.
--
-- vtsls over typescript-language-server: it wraps the same tsserver but exposes
-- the VS Code-only commands (organise imports, go to source definition, file
-- move refactors) and handles large projects with far less latency.

return {
  filetypes = {
    "javascript",
    "javascriptreact",
    "javascript.jsx",
    "typescript",
    "typescriptreact",
    "typescript.tsx",
  },
  root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },

  settings = {
    complete_function_calls = true,
    vtsls = {
      enableMoveToFileCodeAction = true,
      autoUseWorkspaceTsdk = true, -- use the project's TypeScript, not a bundled one
      experimental = {
        maxInlayHintLength = 30,
        completion = { enableServerSideFuzzyMatch = true },
      },
    },
    typescript = {
      updateImportsOnFileMove = { enabled = "always" },
      suggest = { completeFunctionCalls = true },
      -- Inlay hints are computed but off by default; <leader>uh toggles them.
      inlayHints = {
        enumMemberValues = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
        parameterNames = { enabled = "literals" },
        parameterTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        variableTypes = { enabled = false },
      },
      -- tsserver's own formatting is disabled; prettier/biome own that.
      format = { enable = false },
      preferences = {
        importModuleSpecifier = "shortest",
      },
    },
    javascript = {
      updateImportsOnFileMove = { enabled = "always" },
      format = { enable = false },
    },
  },

  on_attach = function(client)
    -- Belt and braces: even with format.enable=false some versions still
    -- advertise formatting, which would let it race conform on save.
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
}
