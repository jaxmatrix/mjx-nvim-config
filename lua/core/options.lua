-- Editor options. Kept deliberately small; anything plugin-specific lives with the plugin.

local env = require("core.env")
local o = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Providers we never use. Each one Neovim probes costs a subprocess at startup.
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

-- ---------------------------------------------------------------------------
-- UI -- intentionally quiet
-- ---------------------------------------------------------------------------
o.number = true
o.relativenumber = true
o.signcolumn = "yes" -- always on, so the gutter never jitters when diagnostics arrive
o.cursorline = true
o.termguicolors = true
o.showmode = false -- lualine shows it
o.laststatus = 3 -- one global statusline, not one per split
-- 'showtabline' is deliberately NOT set here. lualine owns it (via
-- always_show_tabline) and sets it when it loads; setting it up front would
-- just paint an empty bar for the few ms before lualine renders into it.
o.cmdheight = 1
o.pumheight = 10 -- cap the completion popup
o.pumblend = 0
o.winborder = "rounded" -- 0.12: default border for all floats
o.scrolloff = 6
o.sidescrolloff = 8
o.wrap = false
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.fillchars = { eob = " ", fold = " ", foldopen = "▾", foldsep = " ", foldclose = "▸" }
o.shortmess:append("IcC") -- no intro, no ins-completion noise
o.splitbelow = true
o.splitright = true
o.splitkeep = "screen" -- don't scroll the text when a split opens
o.title = true
o.titlestring = "%{fnamemodify(getcwd(), ':t')} - nvim"

-- ---------------------------------------------------------------------------
-- Editing
-- ---------------------------------------------------------------------------
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true
o.shiftround = true
o.ignorecase = true
o.smartcase = true
o.inccommand = "nosplit" -- live :s preview
o.virtualedit = "block"
o.completeopt = "menu,menuone,noselect,popup"
o.jumpoptions = "stack,view"
o.confirm = true -- prompt instead of failing on unsaved changes
o.mouse = "a"

-- ---------------------------------------------------------------------------
-- Folding -- treesitter-based, but everything open on entry
-- ---------------------------------------------------------------------------
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldtext = ""
o.foldlevel = 99
o.foldlevelstart = 99

-- ---------------------------------------------------------------------------
-- Files & persistence
-- ---------------------------------------------------------------------------
o.undofile = true -- pairs with the built-in :Undotree (new in 0.12)
o.undolevels = 10000
o.swapfile = false
o.backup = false
o.writebackup = false
o.autoread = true

-- Default shada keeps 100 registers of unlimited size, which makes both
-- startup and exit noticeably slower once you have been using it a while.
o.shada = "!,'100,<50,s10,h"

-- ---------------------------------------------------------------------------
-- Performance
-- ---------------------------------------------------------------------------
o.updatetime = 200 -- CursorHold / gitsigns / LSP highlight debounce
o.timeoutlen = 300 -- which-key popup delay
o.ttimeoutlen = 10
o.redrawtime = 1500 -- give up on slow syntax rather than freezing
o.synmaxcol = 300 -- don't highlight minified lines
o.maxmempattern = 20000
-- NOTE: 'lazyredraw' is deliberately NOT set. It looks like a performance
-- option but it breaks redraw for async plugins and causes the exact
-- "stuck / frozen" behaviour this config exists to avoid.

-- Faster grep. fzf-lua uses its own rg invocation; this is for :grep.
if vim.fn.executable("rg") == 1 then
  o.grepprg = "rg --vimgrep --smart-case"
  o.grepformat = "%f:%l:%c:%m"
end

-- ---------------------------------------------------------------------------
-- Clipboard
-- ---------------------------------------------------------------------------
-- Scheduled so it never blocks startup while Neovim probes for a provider.
vim.schedule(function()
  if env.is_ssh then
    -- Over SSH there is no local clipboard tool; OSC 52 pushes through the terminal.
    vim.g.clipboard = {
      name = "OSC 52",
      copy = {
        ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
        ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
      },
      paste = {
        ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
        ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
      },
    }
  end
  vim.opt.clipboard = "unnamedplus"
end)

-- ---------------------------------------------------------------------------
-- Per-project config: trust-gated .nvim.lua / .nvimrc
-- ---------------------------------------------------------------------------
-- Neovim 0.12's exrc prompts once per file and remembers the decision, so a
-- repo can ship its own formatter/LSP overrides safely. See README.
o.exrc = true

-- ---------------------------------------------------------------------------
-- Diagnostics -- the "less UI" fix
-- ---------------------------------------------------------------------------
-- No virtual_text: it reflows code as you type and was a major source of the
-- clutter in the old config. Instead the message for the *current line only*
-- renders below it, and everything else is signs + underline.
-- 0.12 removed sign_define() for diagnostics; signs are configured here.
vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = { current_line = true },
  underline = true,
  update_in_insert = false, -- never lint mid-keystroke
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
    header = "",
    prefix = "",
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
    numhl = {
      [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
      [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
    },
  },
})
