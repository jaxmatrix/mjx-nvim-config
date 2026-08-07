-- YAML, with schemas from SchemaStore.
--
-- This is what makes docker-compose.yml, GitHub Actions workflows, k8s
-- manifests and .gitlab-ci.yml autocomplete and validate correctly.

return {
  settings = {
    yaml = {
      validate = true,
      format = { enable = false }, -- prettier owns formatting
      keyOrdering = false, -- alphabetical key ordering is not a real error
      hover = true,
      completion = true,
      -- SchemaStore provides the catalogue; this leaves room for schemas
      -- declared with a `# yaml-language-server: $schema=` modeline.
      schemaStore = { enable = false, url = "" },
      schemas = {}, -- filled in below
    },
    redhat = { telemetry = { enabled = false } },
  },

  before_init = function(_, config)
    local ok, schemastore = pcall(require, "schemastore")
    if ok then
      config.settings.yaml.schemas =
        vim.tbl_deep_extend("force", config.settings.yaml.schemas or {}, schemastore.yaml.schemas())
    end
  end,

  on_attach = function(client)
    -- yamlls advertises formatting even with format.enable = false.
    client.server_capabilities.documentFormattingProvider = false
  end,
}
