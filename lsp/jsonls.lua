-- JSON, with schemas from SchemaStore (package.json, tsconfig, .eslintrc, ...).

return {
  settings = {
    json = {
      validate = { enable = true },
      format = { enable = false }, -- prettier/biome owns formatting
      schemas = {},
    },
  },

  before_init = function(_, config)
    local ok, schemastore = pcall(require, "schemastore")
    if ok then
      config.settings.json.schemas = schemastore.json.schemas()
    end
  end,

  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false
  end,
}
