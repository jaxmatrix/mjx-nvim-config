-- Fuzzy finding: fzf-lua.
--
-- Uses the real fzf binary over a pipe, so filtering happens in a separate
-- process and never blocks the editor -- unlike Lua-side sorters, which is why
-- telescope stutters on large repos. Backed by ripgrep and fd.

return {
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    dependencies = { "echasnovski/mini.icons" },
    keys = {
      -- Files & buffers
      { "<leader><leader>", "<cmd>FzfLua files<cr>", desc = "Find files" },
      { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find files" },
      {
        "<leader>fF",
        function()
          require("fzf-lua").files({ cwd = vim.fn.expand("%:p:h") })
        end,
        desc = "Find files (buffer dir)",
      },
      { "<leader>fr", "<cmd>FzfLua oldfiles<cr>", desc = "Recent files" },
      { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
      { "<leader>fg", "<cmd>FzfLua git_files<cr>", desc = "Git files" },

      -- Grep (ripgrep)
      { "<leader>/", "<cmd>FzfLua live_grep<cr>", desc = "Grep (live)" },
      { "<leader>sg", "<cmd>FzfLua live_grep<cr>", desc = "Grep (live)" },
      { "<leader>sw", "<cmd>FzfLua grep_cword<cr>", desc = "Grep word under cursor" },
      { "<leader>sw", "<cmd>FzfLua grep_visual<cr>", mode = "x", desc = "Grep selection" },
      { "<leader>sb", "<cmd>FzfLua lgrep_curbuf<cr>", desc = "Grep current buffer" },

      -- Symbols & diagnostics
      { "<leader>ss", "<cmd>FzfLua lsp_document_symbols<cr>", desc = "Document symbols" },
      { "<leader>sS", "<cmd>FzfLua lsp_live_workspace_symbols<cr>", desc = "Workspace symbols" },
      { "<leader>sd", "<cmd>FzfLua diagnostics_document<cr>", desc = "Document diagnostics" },
      { "<leader>sD", "<cmd>FzfLua diagnostics_workspace<cr>", desc = "Workspace diagnostics" },

      -- Vim internals
      { "<leader>sk", "<cmd>FzfLua keymaps<cr>", desc = "Keymaps (searchable)" },
      { "<leader>sh", "<cmd>FzfLua helptags<cr>", desc = "Help tags" },
      { "<leader>sc", "<cmd>FzfLua commands<cr>", desc = "Commands" },
      { "<leader>s:", "<cmd>FzfLua command_history<cr>", desc = "Command history" },
      { "<leader>sr", "<cmd>FzfLua registers<cr>", desc = "Registers" },
      { "<leader>sm", "<cmd>FzfLua marks<cr>", desc = "Marks" },
      { "<leader>sj", "<cmd>FzfLua jumps<cr>", desc = "Jumps" },
      { "<leader>sR", "<cmd>FzfLua resume<cr>", desc = "Resume last picker" },
      { "<leader>sq", "<cmd>FzfLua quickfix<cr>", desc = "Quickfix" },

      -- Git
      { "<leader>gc", "<cmd>FzfLua git_commits<cr>", desc = "Git commits (repo)" },
      { "<leader>gC", "<cmd>FzfLua git_bcommits<cr>", desc = "Git commits (buffer)" },
      { "<leader>gB", "<cmd>FzfLua git_branches<cr>", desc = "Git branches" },
      { "<leader>gs", "<cmd>FzfLua git_status<cr>", desc = "Git status" },
    },
    opts = function()
      local actions = require("fzf-lua.actions")
      return {
        "default-title", -- clean profile: no extra header lines
        fzf_colors = true, -- inherit the colorscheme instead of fzf's defaults

        winopts = {
          height = 0.85,
          width = 0.85,
          row = 0.4,
          border = "rounded",
          backdrop = 100, -- no dimming overlay
          preview = {
            default = "builtin", -- treesitter-highlighted, no bat subprocess
            border = "rounded",
            layout = "flex",
            flip_columns = 140,
            scrollbar = "float",
            delay = 40, -- render the preview quickly but not on every keystroke
          },
        },

        keymap = {
          builtin = {
            ["<C-/>"] = "toggle-help",
            ["<C-e>"] = "toggle-preview",
            ["<C-d>"] = "preview-page-down",
            ["<C-u>"] = "preview-page-up",
          },
          fzf = {
            ["ctrl-q"] = "select-all+accept", -- everything to the quickfix list
            ["ctrl-d"] = "preview-page-down",
            ["ctrl-u"] = "preview-page-up",
          },
        },

        actions = {
          files = {
            ["enter"] = actions.file_edit_or_qf,
            ["ctrl-s"] = actions.file_split,
            ["ctrl-v"] = actions.file_vsplit,
            ["ctrl-t"] = actions.file_tabedit,
            ["alt-q"] = actions.file_sel_to_qf,
          },
        },

        files = {
          cwd_prompt = false,
          prompt = "Files  ",
          fd_opts = [[--color=never --type f --hidden --follow --exclude .git --exclude node_modules --exclude target --exclude .venv]],
          rg_opts = [[--color=never --files --hidden --follow -g "!.git" -g "!node_modules" -g "!target" -g "!.venv"]],
        },

        grep = {
          prompt = "Grep  ",
          rg_opts = [[--column --line-number --no-heading --color=always --smart-case --max-columns=512 --hidden -g "!.git" -g "!node_modules" -g "!target" -g "!.venv"]],
        },

        lsp = {
          -- Jump straight there when a symbol has exactly one definition.
          jump1 = true,
          async_or_timeout = 3000,
        },

        diagnostics = { multiline = false },

        previewers = {
          builtin = {
            -- Don't try to treesitter-highlight a huge file inside the preview.
            syntax_limit_b = 1024 * 200,
          },
        },
      }
    end,
    init = function()
      -- fzf-lua is lazy, so register_ui_select() below would not run until the
      -- first time a picker keymap is pressed -- meaning the *first* code
      -- action or rename you ever trigger would fall back to Neovim's plain
      -- numbered prompt. This shim loads fzf-lua on the first vim.ui.select
      -- call and then hands off, so the UI is consistent from the start
      -- without paying for fzf-lua at startup.
      vim.ui.select = function(...)
        require("lazy").load({ plugins = { "fzf-lua" } })
        return vim.ui.select(...)
      end
    end,
    config = function(_, opts)
      local fzf = require("fzf-lua")
      fzf.setup(opts)
      -- Route vim.ui.select (code actions, rename choices) through fzf too, so
      -- there is one selection UI instead of two. This replaces the shim above.
      fzf.register_ui_select()
    end,
  },

  -- Project-wide find & replace, ripgrep-backed. fzf-lua finds; this changes.
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      {
        "<leader>sp",
        function()
          require("grug-far").open({ transient = true })
        end,
        desc = "Search & replace (project)",
      },
      {
        "<leader>sP",
        function()
          require("grug-far").open({ transient = true, prefills = { paths = vim.fn.expand("%") } })
        end,
        desc = "Search & replace (this file)",
      },
      {
        "<leader>sp",
        function()
          require("grug-far").with_visual_selection({ transient = true })
        end,
        mode = "x",
        desc = "Search & replace (selection)",
      },
    },
    opts = { headerMaxWidth = 80 },
  },
}
