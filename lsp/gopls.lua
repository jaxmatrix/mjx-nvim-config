-- Go.

return {
  settings = {
    gopls = {
      gofumpt = true, -- match the conform formatter, so LSP fallback agrees
      usePlaceholders = true,
      completeUnimported = true,
      staticcheck = true, -- the bulk of gopls' useful diagnostics
      directoryFilters = { "-.git", "-node_modules", "-vendor" },
      semanticTokens = true,
      analyses = {
        unusedparams = true,
        unusedwrite = true,
        useany = true,
        nilness = true,
        shadow = false, -- too noisy in idiomatic Go
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
      codelenses = {
        gc_details = false,
        generate = true,
        test = true,
        tidy = true,
        upgrade_dependency = true,
      },
    },
  },
}
