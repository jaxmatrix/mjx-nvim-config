-- Editing quality-of-life. Everything here is small, deferred, and does one job.
--
-- Not included, on purpose: an undo-tree plugin (Neovim 0.12 ships :Undotree,
-- bound to <leader>uu) and an indent-guide plugin (constant virtual-text
-- redraw for decoration only).

return {
  -- Auto-pairs. mini.pairs is treesitter-unaware but ~10x smaller than
  -- nvim-autopairs and does not hook every keystroke through a rule engine.
  {
    "echasnovski/mini.pairs",
    event = "InsertEnter",
    opts = {
      modes = { insert = true, command = true, terminal = false },
      -- Don't pair when the next character is a word character or a closing pair.
      mappings = {
        ["`"] = { action = "closeopen", pair = "``", neigh_pattern = "[^\\`].", register = { cr = false } },
      },
    },
  },

  -- ys/cs/ds to add, change and delete surrounding pairs.
  {
    "echasnovski/mini.surround",
    keys = {
      { "gsa", desc = "Add surrounding", mode = { "n", "x" } },
      { "gsd", desc = "Delete surrounding" },
      { "gsr", desc = "Replace surrounding" },
      { "gsf", desc = "Find surrounding (right)" },
      { "gsF", desc = "Find surrounding (left)" },
      { "gsh", desc = "Highlight surrounding" },
    },
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
      },
    },
  },

  -- Better a/i textobjects: aq/iq for any quote, ab/ib for any bracket,
  -- af/if for a function call, and counts like `2if`.
  {
    "echasnovski/mini.ai",
    event = "VeryLazy",
    opts = function()
      local ai = require("mini.ai")
      return {
        n_lines = 500,
        custom_textobjects = {
          o = ai.gen_spec.treesitter({
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
          d = { "%f[%d]%d+" }, -- digits
          e = { -- word with case awareness: camelCase, snake_case
            { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
            "^().*()$",
          },
        },
      }
    end,
  },

  -- TODO / FIXME / HACK highlighting, plus a searchable list of them.
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>st", "<cmd>TodoFzfLua<cr>", desc = "Todo comments" },
      { "<leader>sT", "<cmd>TodoFzfLua keywords=TODO,FIX,FIXME<cr>", desc = "Todo/Fix/Fixme" },
      { "<leader>xt", "<cmd>TodoQuickFix<cr>", desc = "Todo (quickfix)" },
      {
        "]t",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Next todo",
      },
      {
        "[t",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "Prev todo",
      },
    },
    opts = {
      signs = false, -- the sign column belongs to git and diagnostics
      highlight = { multiline = false, pattern = [[.*<(KEYWORDS)\s*:]] },
      search = { pattern = [[\b(KEYWORDS):]] },
    },
  },

  -- Session save/restore, per directory. <leader>qs on startup puts you back
  -- exactly where you were.
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore session (this dir)",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load({ last = true })
        end,
        desc = "Restore last session",
      },
      {
        "<leader>qd",
        function()
          require("persistence").stop()
        end,
        desc = "Don't save this session",
      },
    },
    opts = {
      -- Don't try to serialise buffers that cannot be restored.
      options = { "buffers", "curdir", "tabpages", "winsize", "help" },
    },
  },
}
