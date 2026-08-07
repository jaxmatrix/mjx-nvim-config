-- Treesitter.
--
-- Context: nvim-treesitter was ARCHIVED on 2026-04-03. Neovim 0.12 ships
-- treesitter in core, but only bundles queries for c, lua, markdown,
-- markdown_inline, query, vim and vimdoc -- and has no built-in :TSInstall.
--
-- So the `main` branch (a 0.12-native rewrite) is used purely as a parser and
-- query *installer*. Highlighting itself is started by core, from the FileType
-- autocmd in lua/core/autocmds.lua. The old `master` branch does not work on
-- 0.12 at all.
--
-- Both repos are pinned to their final commit, since neither will move again.
-- If this ever breaks, see the "Treesitter" section of README.md for the
-- tree-sitter-manager.nvim fallback.

-- Exactly the parsers this setup needs. Not the 200+ set LazyVim installs --
-- every extra parser is a compile on install and a file to stat on startup.
local PARSERS = {
  -- requested languages
  "python",
  "typescript",
  "tsx",
  "javascript",
  "jsdoc",
  "rust",
  "yaml",
  "dockerfile",
  "css",
  "scss",
  "bash",
  "fish",
  "go",
  "gomod",
  "gosum",
  "gowork",
  "lua",
  "luadoc",
  -- C/C++. `c` is bundled with Neovim 0.12, but cpp, doxygen and the
  -- preprocessor-heavy variants are not.
  "cpp",
  "doxygen",
  "cmake",
  -- supporting formats you inevitably open alongside them
  "json", -- jsonc has no parser of its own; it reuses this one
  "toml",
  "html",
  "sql",
  "make",
  "ninja",
  "regex",
  "printf",
  "xml",
  "hcl",
  "terraform",
  "comment",
  -- git buffers (diffview, commit messages, PR review)
  "diff",
  "git_config",
  "git_rebase",
  "gitcommit",
  "gitattributes",
  "gitignore",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    commit = "7b6cc8949f9999c5ed91436cbe24aa5f99c42025", -- final commit before archival
    lazy = false, -- must be on the rtp before the first FileType fires
    priority = 900,
    build = ":TSUpdate",
    cmd = { "TSInstall", "TSUpdate", "TSLog", "TSUninstall" },
    opts = {
      install_dir = vim.fn.stdpath("data") .. "/site",
    },
    config = function(_, opts)
      local ts = require("nvim-treesitter")
      ts.setup(opts)

      -- Install anything missing, asynchronously, after the UI is up. Never
      -- blocks startup; a fresh machine just gets highlighting a few seconds in.
      vim.schedule(function()
        local installed = {}
        for _, p in ipairs(ts.get_installed("parsers")) do
          installed[p] = true
        end
        local missing = vim.tbl_filter(function(p)
          return not installed[p]
        end, PARSERS)
        if #missing > 0 then
          vim.notify(("Installing %d treesitter parsers..."):format(#missing), vim.log.levels.INFO)
          ts.install(missing):await(function()
            vim.notify("Treesitter parsers installed", vim.log.levels.INFO)
          end)
        end
      end)

      vim.api.nvim_create_user_command("TSUpdateAll", function()
        require("nvim-treesitter").update()
      end, { desc = "Update all treesitter parsers" })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    commit = "898ee307df58f854d11cd7edd06472574d48014e",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")
      local swap = require("nvim-treesitter-textobjects.swap")

      -- af/if = function, ac/ic = class, aa/ia = parameter, etc.
      local objects = {
        ["af"] = "@function.outer",
        ["if"] = "@function.inner",
        ["ac"] = "@class.outer",
        ["ic"] = "@class.inner",
        ["aa"] = "@parameter.outer",
        ["ia"] = "@parameter.inner",
        ["ai"] = "@conditional.outer",
        ["ii"] = "@conditional.inner",
        ["al"] = "@loop.outer",
        ["il"] = "@loop.inner",
        ["a/"] = "@comment.outer",
      }
      for lhs, obj in pairs(objects) do
        vim.keymap.set({ "x", "o" }, lhs, function()
          select.select_textobject(obj, "textobjects")
        end, { desc = "Textobject " .. obj })
      end

      -- ]f/[f jump between functions, ]c/[c between classes.
      local moves = {
        { "]f", "@function.outer", "next_start", "Next function" },
        { "[f", "@function.outer", "previous_start", "Prev function" },
        { "]F", "@function.outer", "next_end", "Next function end" },
        { "[F", "@function.outer", "previous_end", "Prev function end" },
        { "]c", "@class.outer", "next_start", "Next class" },
        { "[c", "@class.outer", "previous_start", "Prev class" },
      }
      for _, m in ipairs(moves) do
        vim.keymap.set({ "n", "x", "o" }, m[1], function()
          move["goto_" .. m[3]](m[2], "textobjects")
        end, { desc = m[4] })
      end

      vim.keymap.set("n", "<leader>cs", function()
        swap.swap_next("@parameter.inner")
      end, { desc = "Swap parameter next" })
      vim.keymap.set("n", "<leader>cS", function()
        swap.swap_previous("@parameter.inner")
      end, { desc = "Swap parameter prev" })
    end,
  },

  -- Auto-close and rename JSX/HTML tags.
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "xml", "javascriptreact", "typescriptreact", "svelte", "vue", "markdown" },
    opts = {},
  },

  -- Neovim 0.12 has built-in `gc` commenting, but it uses a single
  -- commentstring per filetype -- wrong inside JSX, embedded CSS, etc.
  -- This makes it treesitter-context-aware.
  {
    "folke/ts-comments.nvim",
    event = "VeryLazy",
    opts = {},
  },
}
