-- CSS / SCSS / Sass / Less.

return {
  filetypes = { "css", "scss", "less", "sass" },
  settings = {
    css = {
      validate = true,
      -- Tailwind and CSS-modules directives are not errors.
      lint = { unknownAtRules = "ignore" },
    },
    scss = {
      validate = true,
      lint = { unknownAtRules = "ignore" },
    },
    less = { validate = true },
  },

  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false -- prettier owns it
  end,
}
