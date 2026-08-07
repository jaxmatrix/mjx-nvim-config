-- Filetype detection gaps Neovim does not cover out of the box.
-- Required so the right LSP/linter/formatter attaches for Docker and Compose.

vim.filetype.add({
  filename = {
    ["Dockerfile"] = "dockerfile",
    ["Containerfile"] = "dockerfile",
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
    [".env"] = "sh",
    ["Justfile"] = "just",
    ["justfile"] = "just",
  },
  pattern = {
    -- Dockerfile.dev, Dockerfile.prod, api.Dockerfile
    ["[Dd]ockerfile.*"] = "dockerfile",
    [".*%.[Dd]ockerfile"] = "dockerfile",
    ["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
    ["compose.*%.ya?ml"] = "yaml.docker-compose",
    -- GitHub Actions get schema validation from yamlls
    [".*/%.github/workflows/.*%.ya?ml"] = "yaml.ghaction",
    ["%.env%..*"] = "sh",
  },
  extension = {
    sass = "sass",
    fish = "fish",
    mdx = "markdown",
  },
})
