-- TOML (pyproject.toml, Cargo.toml, rustfmt.toml, ...).
-- crates.nvim handles Cargo.toml dependency versions on top of this.

return {
  filetypes = { "toml" },
  settings = {
    evenBetterToml = {
      schema = { enabled = true, catalogs = { "https://www.schemastore.org/api/json/catalog.json" } },
      formatter = { alignEntries = false },
    },
  },
}
