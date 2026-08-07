-- Dockerfile. Completion and basic checks; hadolint (via nvim-lint) provides
-- the actually useful best-practice diagnostics.

return {
  filetypes = { "dockerfile" },
  root_markers = { "Dockerfile", "Containerfile", ".git" },
  settings = {
    docker = {
      languageserver = {
        formatter = { ignoreMultilineInstructions = true },
      },
    },
  },
}
