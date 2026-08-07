-- Completion: blink.cmp.
--
-- Chosen over Neovim 0.12's native vim.lsp.completion because native has no
-- snippet, path or buffer sources and no fuzzy ranking. blink's matcher is a
-- Rust SIMD implementation that runs in well under a millisecond per keystroke,
-- so it is also faster than nvim-cmp while doing more.

return {
  {
    "saghen/blink.cmp",
    version = "1.*", -- prebuilt Rust binary ships with the tag; no cargo build needed
    event = { "InsertEnter", "CmdlineEnter" },
    -- blink's built-in snippet source reads friendly-snippets straight off the
    -- runtimepath; no luasnip or extra loader call needed.
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = {
        preset = "none",

        ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
        ["<C-e>"] = { "hide", "fallback" },
        ["<CR>"] = { "accept", "fallback" },

        -- Tab accepts when the menu is open, otherwise jumps snippet
        -- placeholders, otherwise inserts a real tab.
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },

        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
      },

      appearance = { nerd_font_variant = "mono" },

      completion = {
        list = {
          selection = { preselect = false, auto_insert = false },
        },
        menu = {
          border = "rounded",
          draw = {
            treesitter = { "lsp" },
            columns = {
              { "kind_icon" },
              { "label", "label_description", gap = 1 },
              { "source_name" },
            },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200, -- don't flash docs while you are typing fast
          window = { border = "rounded" },
        },
        ghost_text = { enabled = false }, -- inline preview text is visual noise
        accept = { auto_brackets = { enabled = true } },
      },

      signature = { enabled = true, window = { border = "rounded" } },

      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
          -- Only scan visible buffers, not every loaded one.
          buffer = {
            opts = {
              get_bufnrs = function()
                return vim
                  .iter(vim.api.nvim_list_wins())
                  :map(function(win)
                    return vim.api.nvim_win_get_buf(win)
                  end)
                  :filter(function(buf)
                    return vim.bo[buf].buftype == "" and not vim.b[buf].bigfile
                  end)
                  :totable()
              end,
            },
          },
          lsp = { score_offset = 3 },
          path = { score_offset = 1 },
        },
      },

      snippets = {
        preset = "default",
        -- User snippets in ~/.config/nvim/snippets (VSCode format).
      },

      cmdline = {
        enabled = true,
        keymap = {
          preset = "none",
          ["<Tab>"] = { "show_and_insert", "select_next" },
          ["<S-Tab>"] = { "show_and_insert", "select_prev" },
          ["<C-n>"] = { "select_next" },
          ["<C-p>"] = { "select_prev" },
          ["<C-e>"] = { "cancel" },
          -- <CR> deliberately unmapped: falls through to native cmdline execute,
          -- so Enter runs what you typed instead of accepting a suggestion.
        },
        completion = {
          menu = { auto_show = true },
          -- Nothing is selected until <Tab>; auto_insert then writes the
          -- selection into the cmdline, so <CR> runs exactly what is on the line.
          list = { selection = { preselect = false, auto_insert = true } },
          ghost_text = { enabled = false },
        },
      },

      fuzzy = {
        implementation = "prefer_rust_with_warning",
        sorts = { "exact", "score", "sort_text" },
      },
    },
    opts_extend = { "sources.default" },
  },
}
