-- docker-compose.yml.
--
-- Note the filetype: lua/../after/ftplugin and Neovim's filetype detection map
-- compose files to `yaml.docker-compose`, so both this server and yamlls
-- attach -- compose-specific completion from one, schema validation from the
-- other.

return {
  filetypes = { "yaml.docker-compose" },
  root_markers = { "docker-compose.yml", "docker-compose.yaml", "compose.yml", "compose.yaml", ".git" },
}
