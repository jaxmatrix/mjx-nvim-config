-- UI: statusline, keybinding viewer, terminal, lazygit, emoji.
--
-- Deliberately absent: noice.nvim, dressing.nvim, bufferline.nvim, nvim-notify,
-- and any dashboard. Between them they were the bulk of the "too much UI" and
-- the startup stalls in the previous config.

return {
  -- snacks provides several small, independently-toggleable pieces. Only the
  -- ones listed here are on; everything else in the plugin stays dormant.
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true, size = 1.5 * 1024 * 1024 },
      quickfile = { enabled = true }, -- render the file before plugins finish loading
      statuscolumn = { enabled = true, folds = { open = true } },
      input = { enabled = true }, -- a decent vim.ui.input without dressing.nvim
      terminal = { enabled = true },
      lazygit = { enabled = true, configure = true },
      scratch = { enabled = true },

      notifier = {
        enabled = true,
        timeout = 2000,
        top_down = false, -- notifications rise from the bottom, out of the way
        style = "compact",
      },

      -- Everything below is explicitly off.
      dashboard = { enabled = false },
      explorer = { enabled = false }, -- oil + neo-tree cover this
      indent = { enabled = false },
      picker = { enabled = false }, -- fzf-lua is the picker
      scroll = { enabled = false }, -- smooth scroll costs frames for no function
      words = { enabled = false },
      dim = { enabled = false },
      animate = { enabled = false },
      zen = { enabled = false },
    },
    keys = {
      -- Terminal
      {
        "<leader>tt",
        function()
          Snacks.terminal.toggle()
        end,
        desc = "Terminal (toggle)",
        mode = { "n", "t" },
      },
      {
        "<C-\\>",
        function()
          Snacks.terminal.toggle()
        end,
        desc = "Terminal (toggle)",
        mode = { "n", "t" },
      },
      {
        "<leader>tf",
        function()
          Snacks.terminal(nil, { win = { position = "float" } })
        end,
        desc = "Terminal (float)",
      },
      {
        "<leader>ts",
        function()
          Snacks.terminal(nil, { win = { position = "bottom", height = 0.3 } })
        end,
        desc = "Terminal (split)",
      },
      {
        "<leader>tr",
        function()
          Snacks.terminal(nil, { cwd = require("core.env").root() })
        end,
        desc = "Terminal (project root)",
      },

      -- Lazygit
      {
        "<leader>gg",
        function()
          Snacks.lazygit({ cwd = require("core.env").root() })
        end,
        desc = "Lazygit (project root)",
      },
      {
        "<leader>gG",
        function()
          Snacks.lazygit()
        end,
        desc = "Lazygit (cwd)",
      },
      {
        "<leader>gl",
        function()
          Snacks.lazygit.log({ cwd = require("core.env").root() })
        end,
        desc = "Lazygit log",
      },
      {
        "<leader>gf",
        function()
          Snacks.lazygit.log_file()
        end,
        desc = "Lazygit file history",
      },

      -- Misc
      {
        "<leader>.",
        function()
          Snacks.scratch()
        end,
        desc = "Scratch buffer",
      },
      {
        "<leader>un",
        function()
          Snacks.notifier.hide()
        end,
        desc = "Dismiss notifications",
      },
      {
        "<leader>sn",
        function()
          Snacks.notifier.show_history()
        end,
        desc = "Notification history",
      },
      {
        "<leader>bR",
        function()
          Snacks.rename.rename_file()
        end,
        desc = "Rename file (LSP-aware)",
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          -- Route vim.notify through snacks once it exists, so early errors
          -- still use the built-in and are never swallowed.
          _G.dd = function(...)
            Snacks.debug.inspect(...)
          end
          vim.print = _G.dd
        end,
      })
    end,
  },

  -- Statusline + tabline. Powerline separators, no separate bufferline plugin:
  -- lualine's own `buffers` and `tabs` components cover it, share the theme,
  -- and cost nothing extra since lualine is loaded anyway.
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "echasnovski/mini.icons" },
    keys = {
      -- The numbers shown in the tabline are buffer *positions*, and
      -- LualineBuffersJump uses the same positions -- so what you see is what
      -- you press. `!` makes an out-of-range jump a no-op instead of an error.
      { "<A-1>", "<cmd>LualineBuffersJump! 1<cr>", desc = "Buffer 1" },
      { "<A-2>", "<cmd>LualineBuffersJump! 2<cr>", desc = "Buffer 2" },
      { "<A-3>", "<cmd>LualineBuffersJump! 3<cr>", desc = "Buffer 3" },
      { "<A-4>", "<cmd>LualineBuffersJump! 4<cr>", desc = "Buffer 4" },
      { "<A-5>", "<cmd>LualineBuffersJump! 5<cr>", desc = "Buffer 5" },
      { "<A-6>", "<cmd>LualineBuffersJump! 6<cr>", desc = "Buffer 6" },
      { "<A-7>", "<cmd>LualineBuffersJump! 7<cr>", desc = "Buffer 7" },
      { "<A-8>", "<cmd>LualineBuffersJump! 8<cr>", desc = "Buffer 8" },
      { "<A-9>", "<cmd>LualineBuffersJump! 9<cr>", desc = "Buffer 9" },
      { "<A-0>", "<cmd>LualineBuffersJump! $<cr>", desc = "Last buffer" },
    },
    opts = function()
      local minimal = vim.g.lualine_minimal -- set by the ssh profile

      return {
        options = {
          theme = "tokyonight",
          globalstatus = true, -- one statusline for all splits (laststatus=3)
          component_separators = { left = "", right = "" },
          section_separators = minimal and { left = "", right = "" } or { left = "", right = "" },
          disabled_filetypes = {
            statusline = { "neo-tree", "oil", "snacks_dashboard", "DiffviewFiles", "DiffviewFileHistory" },
            winbar = {},
          },
          refresh = { statusline = 200 }, -- 5 Hz is plenty and much cheaper than the default
          -- Keep the buffer bar up even with a single buffer open, so the bar
          -- does not appear and disappear as you open files. lualine sets
          -- 'showtabline' from this.
          always_show_tabline = true,
        },
        sections = {
          lualine_a = {
            {
              "mode",
              fmt = function(s)
                return s:sub(1, 1)
              end,
            },
          },
          lualine_b = {
            { "branch", icon = "" },
            {
              "diff",
              symbols = { added = " ", modified = " ", removed = " " },
              source = function()
                local gs = vim.b.gitsigns_status_dict
                if gs then
                  return { added = gs.added, modified = gs.changed, removed = gs.removed }
                end
              end,
            },
          },
          lualine_c = {
            {
              "filename",
              path = 1, -- relative path, so you know which of three index.ts this is
              symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" },
            },
          },
          lualine_x = {
            {
              "diagnostics",
              symbols = { error = " ", warn = " ", info = " ", hint = " " },
            },
            -- Which LSP servers are attached -- the fastest way to tell whether
            -- diagnostics are missing because there is a bug or because nothing
            -- is running.
            {
              function()
                local names = {}
                for _, c in pairs(vim.lsp.get_clients({ bufnr = 0 })) do
                  names[#names + 1] = c.name
                end
                return #names > 0 and ("  " .. table.concat(names, ",")) or ""
              end,
              cond = function()
                return not minimal
              end,
            },
            { "filetype", icon_only = true, separator = "" },
          },
          lualine_y = { { "progress" } },
          lualine_z = { { "location" } },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { { "filename", path = 1 } },
          lualine_x = { "location" },
          lualine_y = {},
          lualine_z = {},
        },

        -- The bar across the top: open buffers on the left, tab pages on the
        -- right (the tabs half only appears once you have more than one).
        tabline = {
          lualine_a = {
            {
              "buffers",
              mode = 2, -- position number + icon + name, matching <A-1>..<A-9>
              show_filename_only = true,
              hide_filename_extension = false,
              show_modified_status = true,
              -- Leave room for the tabs section on the right.
              max_length = function()
                return vim.o.columns - 20
              end,
              symbols = {
                modified = " ●",
                alternate_file = "", -- the default '#' prefix is just noise
                directory = " ",
              },
              filetype_names = {
                oil = "Oil",
                ["neo-tree"] = "Explorer",
                fzf = "FZF",
                lazy = "Lazy",
                mason = "Mason",
                octo = "Octo",
                DiffviewFiles = "Diffview",
              },
            },
          },
          lualine_z = {
            {
              "tabs",
              mode = 1, -- tab number; names are rarely meaningful
              cond = function()
                return vim.fn.tabpagenr("$") > 1
              end,
            },
          },
        },

        extensions = { "lazy", "mason", "neo-tree", "quickfix", "oil" },
      }
    end,
  },

  -- The keybinding viewer. Press <leader> and wait, or <leader>? for
  -- everything that applies to the current buffer.
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      delay = function(ctx)
        return ctx.plugin and 0 or 300
      end,
      win = { border = "rounded", padding = { 1, 2 } },
      icons = { mappings = true },
      spec = {
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code" },
        { "<leader>f", group = "file/find" },
        { "<leader>g", group = "git" },
        { "<leader>gd", group = "diff" },
        { "<leader>gh", group = "hunk" },
        { "<leader>i", group = "insert" },
        { "<leader>s", group = "search" },
        { "<leader>t", group = "terminal" },
        { "<leader>u", group = "ui/toggle" },
        { "<leader>x", group = "diagnostics/quickfix" },
        { "[", group = "prev" },
        { "]", group = "next" },
        { "g", group = "goto" },
        { "z", group = "fold" },
      },
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer keymaps",
      },
      {
        "<leader>uk",
        function()
          require("which-key").show({ global = true })
        end,
        desc = "All keymaps",
      },
    },
  },

  -- Emoji and kaomoji insertion, routed through fzf-lua's ui.select.
  {
    "allaman/emoji.nvim",
    cmd = "Emoji",
    dependencies = { "ibhagwan/fzf-lua" },
    -- Disabled over SSH by profiles/ssh.lua; host profiles (e.g. pvm) may keep it.
    keys = {
      { "<leader>ie", "<cmd>Emoji insert<cr>", desc = "Insert emoji" },
      { "<leader>ig", "<cmd>Emoji by-group<cr>", desc = "Insert emoji (by group)" },
      { "<leader>ik", "<cmd>Emoji kaomoji<cr>", desc = "Insert kaomoji" },
    },
    opts = { enable_cmp_integration = false },
  },

  -- Icons. mini.icons is a drop-in for nvim-web-devicons but lazier and
  -- noticeably faster to load.
  {
    "echasnovski/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      -- Plugins that hard-require nvim-web-devicons transparently get this.
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },
}
