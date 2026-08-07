-- Lua. Neovim API types come from lazydev.nvim, which is why there is no
-- workspace.library list here -- lazydev adds paths on demand, which is much
-- faster than loading the whole runtime up front.

return {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        checkThirdParty = false,
        -- lazydev populates this lazily.
      },
      completion = { callSnippet = "Replace" },
      diagnostics = {
        globals = { "vim", "Snacks" },
        unusedLocalExclude = { "_*" },
      },
      hint = {
        enable = true,
        arrayIndex = "Disable",
        setType = false,
        paramName = "Disable",
      },
      codeLens = { enable = true },
      format = { enable = false }, -- stylua owns formatting
      telemetry = { enable = false },
      doc = { privateName = { "^_" } },
    },
  },

  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false
  end,
}
