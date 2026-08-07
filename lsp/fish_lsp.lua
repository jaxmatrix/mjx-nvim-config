-- Fish shell.
--
-- fish-lsp is comparatively young. It is enabled only when the binary is
-- actually present (see lua/plugins/lsp.lua), and if it ever misbehaves you
-- still get treesitter highlighting, `fish -n` linting via nvim-lint, and
-- fish_indent formatting via conform -- which is most of the value.

return {
  cmd = { "fish-lsp", "start" },
  filetypes = { "fish" },
  root_markers = { "config.fish", "functions", ".git" },
  cmd_env = { fish_lsp_show_client_popups = "false" },
}
