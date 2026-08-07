-- Git: signs, diff review, and pull requests.
--
-- The core requirement is "see the diff between the file I'm pushing in a PR
-- and the target branch". That is <leader>gdb, which resolves the repository's
-- real default branch at runtime (from the remote HEAD) and diffs against the
-- merge-base -- so you see your changes, not unrelated commits the target
-- branch picked up since you branched.

local util = require("core.util")

--- `<default-branch>...HEAD` -- three dots means "diff against the merge-base".
local function base_range()
  local branch = util.default_branch()
  if not branch then
    vim.notify("Could not determine the default branch", vim.log.levels.ERROR)
    return nil
  end
  return branch .. "...HEAD"
end

return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      signs_staged_enable = true,
      -- Inline blame is off by default: a virtual-text line that follows your
      -- cursor is exactly the kind of UI churn this config avoids. <leader>gb
      -- toggles it when you want it.
      current_line_blame = false,
      current_line_blame_opts = { delay = 300, virt_text_pos = "eol" },
      max_file_length = 20000, -- skip files the bigfile guard would also skip
      watch_gitdir = { follow_files = true },
      attach_to_untracked = true,
      preview_config = { border = "rounded" },

      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "Git: " .. desc })
        end

        -- Hunk navigation. In a diff buffer, fall back to plain ]c/[c.
        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next hunk")
        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Prev hunk")

        map("n", "<leader>ghs", gs.stage_hunk, "Stage hunk")
        map("n", "<leader>ghr", gs.reset_hunk, "Reset hunk")
        map("x", "<leader>ghs", function()
          gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Stage selection")
        map("x", "<leader>ghr", function()
          gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Reset selection")
        map("n", "<leader>ghS", gs.stage_buffer, "Stage buffer")
        map("n", "<leader>ghR", gs.reset_buffer, "Reset buffer")
        map("n", "<leader>ghu", gs.undo_stage_hunk, "Undo stage hunk")
        map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview hunk")
        map("n", "<leader>ghd", gs.diffthis, "Diff this file")
        map("n", "<leader>ghb", function()
          gs.blame_line({ full = true })
        end, "Blame line (full)")
        map("n", "<leader>gb", gs.toggle_current_line_blame, "Toggle inline blame")
        map({ "o", "x" }, "ih", gs.select_hunk, "Select hunk")
      end,
    },
  },

  -- Diff review. This is the "see the PR diff" workhorse.
  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewToggleFiles",
      "DiffviewFocusFiles",
      "DiffviewFileHistory",
      "DiffviewRefresh",
    },
    keys = {
      { "<leader>gd", "", desc = "+diff" },
      {
        "<leader>gdb",
        function()
          local range = base_range()
          if range then
            vim.cmd("DiffviewOpen " .. range)
          end
        end,
        desc = "Diff vs target branch (PR diff)",
      },
      { "<leader>gdo", "<cmd>DiffviewOpen<cr>", desc = "Diff working tree" },
      { "<leader>gds", "<cmd>DiffviewOpen --staged<cr>", desc = "Diff staged" },
      { "<leader>gdh", "<cmd>DiffviewFileHistory<cr>", desc = "File history (repo)" },
      { "<leader>gdf", "<cmd>DiffviewFileHistory --follow %<cr>", desc = "File history (this file)" },
      {
        "<leader>gdl",
        function()
          local range = base_range()
          if range then
            vim.cmd("DiffviewFileHistory --range=" .. range .. " --right-only --no-merges")
          end
        end,
        desc = "Commits on this branch",
      },
      { "<leader>gdq", "<cmd>DiffviewClose<cr>", desc = "Close diffview" },
      {
        "<leader>gdc",
        function()
          vim.ui.input({ prompt = "Diff against (rev/branch): " }, function(rev)
            if rev and rev ~= "" then
              vim.cmd("DiffviewOpen " .. rev)
            end
          end)
        end,
        desc = "Diff vs custom rev",
      },
    },
    opts = {
      enhanced_diff_hl = true,
      view = {
        default = { winbar_info = true },
        merge_tool = { layout = "diff3_mixed", disable_diagnostics = true },
        file_history = { winbar_info = true },
      },
      file_panel = {
        listing_style = "tree",
        win_config = { width = 32 },
      },
      keymaps = {
        view = {
          { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } },
          { "n", "<leader>e", "<cmd>DiffviewToggleFiles<cr>", { desc = "Toggle file panel" } },
        },
        file_panel = {
          { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } },
        },
        file_history_panel = {
          { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } },
        },
      },
    },
  },

  -- Pull requests: list, read, review, comment, approve. Uses `gh`, already
  -- authenticated on this machine.
  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    event = { { event = "BufReadCmd", pattern = "octo://*" } },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "ibhagwan/fzf-lua",
      "echasnovski/mini.icons",
    },
    keys = {
      {
        "<leader>go",
        function()
          require("octo.utils").get_pull_request_for_current_branch(function(pr)
            vim.cmd("edit octo://" .. pr.repo .. "/pull/" .. pr.number)
          end)
        end,
        desc = "PR for current branch",
      },
      { "<leader>gp", "<cmd>Octo pr list<cr>", desc = "List PRs" },
      { "<leader>gP", "<cmd>Octo pr search<cr>", desc = "Search PRs" },
      { "<leader>gA", "<cmd>Octo review start<cr>", desc = "Start PR review" },
      { "<leader>gR", "<cmd>Octo review resume<cr>", desc = "Resume PR review" },
      { "<leader>gi", "<cmd>Octo issue list<cr>", desc = "List issues" },
      { "<leader>gI", "<cmd>Octo issue search<cr>", desc = "Search issues" },

      -- which-key labels for octo's buffer-local <localleader> maps
      { "<localleader>a", "", desc = "+assignee", ft = "octo" },
      { "<localleader>c", "", desc = "+comment/code", ft = "octo" },
      { "<localleader>l", "", desc = "+label", ft = "octo" },
      { "<localleader>i", "", desc = "+issue", ft = "octo" },
      { "<localleader>r", "", desc = "+react", ft = "octo" },
      { "<localleader>p", "", desc = "+pr", ft = "octo" },
      { "<localleader>v", "", desc = "+review", ft = "octo" },
      { "<localleader>g", "", desc = "+goto issue", ft = "octo" },
      { "@", "@<C-x><C-o>", mode = "i", ft = "octo", silent = true },
      { "#", "#<C-x><C-o>", mode = "i", ft = "octo", silent = true },
    },
    opts = function()
      -- Render PR bodies and comments as markdown.
      vim.treesitter.language.register("markdown", "octo")

      -- Which GitHub repo is Octo actually talking to? Nothing in its UI says,
      -- and on a fork the answer is easy to get wrong -- so make it askable.
      vim.api.nvim_create_user_command("OctoRepo", function()
        local remote = require("octo.utils").get_remote()
        local order = require("octo.config").values.default_remote
        vim.notify(
          ("Octo target: %s (%s)\nremote order: %s"):format(
            remote.repo or "<none found>",
            remote.host,
            table.concat(order, " -> ")
          ),
          vim.log.levels.INFO
        )
      end, { desc = "Show which repo/remote Octo resolves to" })

      -- octo:// buffers cannot be restored from a session, and persistence.nvim
      -- errors on them at exit. Clearing buftype makes them save cleanly.
      vim.api.nvim_create_autocmd("ExitPre", {
        group = vim.api.nvim_create_augroup("octo_exit_pre", { clear = true }),
        callback = function()
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].filetype == "octo" then
              vim.bo[buf].buftype = ""
            end
          end
        end,
      })

      return {
        picker = "fzf-lua",
        enable_builtin = true,
        default_merge_method = "squash",

        -- Octo tries these remotes in order and takes the FIRST one that
        -- exists. Its shipped default is { "upstream", "origin" }, so in any
        -- repo that has an `upstream` remote -- i.e. any fork -- it silently
        -- targets upstream and never looks at origin. Nothing in the UI says
        -- which repo it picked, which makes it look like a bug in your repo.
        --
        -- Flipped so the repo you actually pushed to wins. If a given project
        -- really does want upstream (you fork, and your PRs are opened against
        -- the parent), override it in that project's .nvim.lua:
        --
        --     vim.g.octo_default_remote = { "upstream", "origin" }
        --
        -- Use :OctoRepo to see which one Octo resolved.
        default_remote = vim.g.octo_default_remote or { "origin", "upstream" },
        -- Projects v2 needs the read:project scope (`gh auth refresh -s read:project`).
        default_to_projects_v2 = false,
        suppress_missing_scope = { projects_v2 = true },
        ui = { use_signcolumn = false, use_signstatus = true },
      }
    end,
  },
}
