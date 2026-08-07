return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000, -- must load before anything that defines highlight groups
    opts = {
      style = "night",
      transparent = false,
      terminal_colors = true,
      styles = {
        comments = { italic = true },
        keywords = { italic = false }, -- italic keywords render poorly in many terminals
        floats = "normal",
        sidebars = "normal",
      },
      -- The default sidebar tint makes the file tree and terminal look like a
      -- different app. Keep one background.
      sidebars = {},
      on_highlights = function(hl, c)
        -- Diagnostics: signs stay coloured, but the underline is subtle so code
        -- stays readable. virtual_lines inherits these.
        hl.DiagnosticUnnecessary = { fg = c.comment, undercurl = true }
        -- Make the current-line diagnostic sit quietly under the code.
        hl.DiagnosticVirtualLinesError = { fg = c.error, bg = c.bg }
        hl.DiagnosticVirtualLinesWarn = { fg = c.warning, bg = c.bg }
        hl.DiagnosticVirtualLinesInfo = { fg = c.info, bg = c.bg }
        hl.DiagnosticVirtualLinesHint = { fg = c.hint, bg = c.bg }
        -- Floating windows: visible border, no jarring background shift.
        hl.NormalFloat = { fg = c.fg, bg = c.bg_dark }
        hl.FloatBorder = { fg = c.blue0, bg = c.bg_dark }
        hl.FloatTitle = { fg = c.blue, bg = c.bg_dark, bold = true }
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },
}
