-- lazy.nvim bootstrap and configuration.
--
-- Chosen over Neovim 0.12's built-in vim.pack because vim.pack has no lazy
-- loading: it packadd's everything at startup. Nearly every plugin here is
-- deferred on a keymap, command, event or filetype, which is what keeps
-- startup under the budget.

local env = require("core.env")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Profile hook: lua/profiles/<name>.lua may export `disable = { "plugin-name" }`
-- to drop plugins on a given machine/context, plus a `setup()` for overrides.
local profile = {}
do
  local ok, mod = pcall(require, "profiles." .. env.profile)
  if ok then
    profile = mod
  elseif env.profile ~= "default" then
    vim.schedule(function()
      vim.notify(("Profile '%s' not found; using default"):format(env.profile), vim.log.levels.WARN)
    end)
  end
end
local disabled = {}
for _, name in ipairs(profile.disable or {}) do
  disabled[name] = true
end

require("lazy").setup({
  spec = { { import = "plugins" } },

  defaults = {
    -- Everything is lazy unless a spec says otherwise. Plugins that genuinely
    -- must load eagerly (the colorscheme, snacks) set `lazy = false` themselves.
    lazy = true,
    version = false, -- track git HEAD; lazy-lock.json is the reproducibility layer
    cond = function(plugin)
      return not disabled[plugin.name]
    end,
  },

  install = { colorscheme = { "tokyonight", "habamax" } },
  ui = { border = "rounded", backdrop = 100 },

  -- Checking GitHub for updates on every start costs a network round trip and
  -- occasionally blocks. Update deliberately with :Lazy update instead.
  checker = { enabled = false },
  change_detection = { enabled = true, notify = false },

  performance = {
    cache = { enabled = true },
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "zipPlugin",
        "tohtml",
        "tutor",
        "rplugin",
        "spellfile",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "osc52",
      },
    },
  },
})

if profile.setup then
  profile.setup()
end

vim.keymap.set("n", "<leader>L", "<cmd>Lazy<cr>", { desc = "Lazy (plugin manager)" })
vim.keymap.set("n", "<leader>uP", "<cmd>Lazy profile<cr>", { desc = "Lazy startup profile" })
