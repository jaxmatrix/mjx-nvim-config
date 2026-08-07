-- Bash / sh. bashls runs shellcheck internally, so the diagnostics you get
-- here are the same ones CI would report.

return {
  filetypes = { "sh", "bash" },
  settings = {
    bashIde = {
      -- Without this, bashls walks the entire repo looking for shell files on
      -- every startup, which is slow in a large monorepo.
      globPattern = "*@(.sh|.inc|.bash|.command)",
      shellcheckPath = vim.fn.exepath("shellcheck"),
      shfmt = {
        spaceRedirects = true,
        binaryNextLine = true,
      },
    },
  },
}
