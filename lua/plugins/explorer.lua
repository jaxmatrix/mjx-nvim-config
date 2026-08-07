-- File exploration. Two tools, deliberately: they solve different problems.
--
--   oil.nvim  (`-`)          edit the filesystem as a buffer -- rename with cw,
--                            delete with dd, create by typing a name, :w applies.
--                            Fastest way to reorganise files. No sidebar.
--
--   neo-tree  (<leader>e)    a persistent tree, for when you want to see the
--                            shape of a project rather than act on it.

return {
  {
    "stevearc/oil.nvim",
    dependencies = { "echasnovski/mini.icons" },
    -- lazy = false is required: oil has to claim the directory buffer before
    -- netrw would, including when nvim is started with a directory argument.
    lazy = false,
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory (oil)" },
      {
        "<leader>fo",
        function()
          require("oil").open_float()
        end,
        desc = "Oil (float)",
      },
    },
    opts = {
      default_file_explorer = true,
      delete_to_trash = true, -- recoverable; plain rm from an editor is unforgiving
      skip_confirm_for_simple_edits = false,
      watch_for_changes = true,
      view_options = {
        show_hidden = true,
        natural_order = true,
        is_always_hidden = function(name)
          return name == ".." or name == ".git"
        end,
      },
      win_options = { wrap = false, signcolumn = "no" },
      float = { padding = 4, max_width = 100, max_height = 30, border = "rounded" },
      keymaps = {
        ["g?"] = "actions.show_help",
        ["<CR>"] = "actions.select",
        ["<C-v>"] = { "actions.select", opts = { vertical = true } },
        ["<C-s>"] = { "actions.select", opts = { horizontal = true } },
        ["<C-t>"] = { "actions.select", opts = { tab = true } },
        ["<C-p>"] = "actions.preview",
        ["<C-c>"] = "actions.close",
        ["<C-l>"] = "actions.refresh",
        ["-"] = "actions.parent",
        ["_"] = "actions.open_cwd",
        ["`"] = "actions.cd",
        ["gs"] = "actions.change_sort",
        ["gx"] = "actions.open_external",
        ["g."] = "actions.toggle_hidden",
        ["g\\"] = "actions.toggle_trash",
      },
      use_default_keymaps = false,
    },
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "echasnovski/mini.icons",
    },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<cr>", desc = "Explorer (neo-tree)" },
      { "<leader>E", "<cmd>Neotree toggle reveal git_status<cr>", desc = "Explorer (git changes)" },
      { "<leader>be", "<cmd>Neotree toggle buffers<cr>", desc = "Explorer (buffers)" },
    },
    opts = {
      close_if_last_window = true,
      popup_border_style = "rounded",
      enable_git_status = true,
      enable_diagnostics = true,
      -- Neo-tree ships several sources; loading only the ones bound above
      -- keeps its startup cost down.
      sources = { "filesystem", "buffers", "git_status" },
      default_component_configs = {
        indent = { with_expanders = true, indent_size = 2 },
        git_status = {
          symbols = {
            added = "",
            modified = "",
            deleted = "✖",
            renamed = "󰁕",
            untracked = "",
            ignored = "",
            unstaged = "󰄱",
            staged = "",
            conflict = "",
          },
        },
      },
      window = {
        width = 32,
        mappings = {
          ["<space>"] = "none", -- reclaim the leader key inside the tree
          ["l"] = "open",
          ["h"] = "close_node",
          ["P"] = { "toggle_preview", config = { use_float = true } },
          ["Y"] = "copy_to_clipboard",
          ["O"] = "system_open",
        },
      },
      filesystem = {
        bind_to_cwd = false,
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true, -- OS-level watching, not polling
        filtered_items = {
          visible = false,
          hide_dotfiles = false,
          hide_gitignored = true,
          hide_by_name = { "node_modules", ".git", "__pycache__", ".venv", "target" },
        },
      },
      event_handlers = {
        {
          event = "neo_tree_window_after_open",
          handler = function()
            vim.opt_local.number = false
            vim.opt_local.relativenumber = false
            vim.opt_local.signcolumn = "no"
          end,
        },
      },
    },
    init = function()
      vim.g.neo_tree_remove_legacy_commands = 1
    end,
    config = function(_, opts)
      require("neo-tree").setup(opts)
      vim.api.nvim_create_user_command("Explorer", "Neotree toggle reveal", {})
    end,
  },
}
