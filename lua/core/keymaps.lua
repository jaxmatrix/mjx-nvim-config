-- Global, plugin-independent keymaps.
--
-- Plugin keymaps live in that plugin's `keys = {}` table in lua/plugins/*.lua so
-- they can trigger lazy-loading. Filetype keymaps live in after/ftplugin/.
-- See KEYBINDINGS.md for the full picture and how to change any of this.

local map = vim.keymap.set

-- ---------------------------------------------------------------------------
-- Basics
-- ---------------------------------------------------------------------------
map("i", "jk", "<Esc>", { desc = "Escape" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map({ "n", "x" }, "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map("n", "<leader>W", "<cmd>wall<cr>", { desc = "Write all" })
map("n", "<leader>q", "<cmd>confirm quit<cr>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>confirm qall<cr>", { desc = "Quit all" })

-- Keep the cursor put when joining and half-paging
map("n", "J", "mzJ`z", { desc = "Join lines (keep cursor)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centred)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centred)" })
map("n", "n", "nzzzv", { desc = "Next match (centred)" })
map("n", "N", "Nzzzv", { desc = "Prev match (centred)" })

-- Move through wrapped lines naturally
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Indent without losing the selection
map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

-- Move selected lines
map("x", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("x", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Paste over a selection without clobbering the unnamed register
map("x", "p", [["_dP]], { desc = "Paste (keep register)" })
map({ "n", "x" }, "<leader>d", [["_d]], { desc = "Delete to black hole" })

-- ---------------------------------------------------------------------------
-- Windows & splits
-- ---------------------------------------------------------------------------
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Height +" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Height -" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Width -" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Width +" })
map("n", "<leader>-", "<C-w>s", { desc = "Split below" })
map("n", "<leader>|", "<C-w>v", { desc = "Split right" })
map("n", "<leader>=", "<C-w>=", { desc = "Equalise splits" })

-- ---------------------------------------------------------------------------
-- Buffers
-- ---------------------------------------------------------------------------
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bb", "<cmd>edit #<cr>", { desc = "Alternate buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
map("n", "<leader>bD", "<cmd>bdelete!<cr>", { desc = "Delete buffer (force)" })
map("n", "<leader>bo", function()
  local cur = vim.api.nvim_get_current_buf()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if b ~= cur and vim.bo[b].buflisted and not vim.bo[b].modified then
      vim.api.nvim_buf_delete(b, {})
    end
  end
end, { desc = "Delete other buffers" })

-- ---------------------------------------------------------------------------
-- Diagnostics (LSP-specific maps are set on LspAttach, see core/autocmds.lua)
-- ---------------------------------------------------------------------------
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, { desc = "Next diagnostic" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, { desc = "Prev diagnostic" })
map("n", "]e", function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "Next error" })
map("n", "[e", function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "Prev error" })
map("n", "<leader>ud", function()
  local on = vim.diagnostic.is_enabled()
  vim.diagnostic.enable(not on)
  vim.notify("Diagnostics " .. (on and "disabled" or "enabled"))
end, { desc = "Toggle diagnostics" })
map("n", "<leader>uv", function()
  local cfg = vim.diagnostic.config()
  local on = cfg.virtual_text and true or false
  vim.diagnostic.config({
    virtual_text = not on and { spacing = 2, prefix = "●" } or false,
    virtual_lines = on and { current_line = true } or false,
  })
  vim.notify("Virtual text " .. (on and "off" or "on"))
end, { desc = "Toggle virtual text" })

-- ---------------------------------------------------------------------------
-- Quickfix & location list
-- ---------------------------------------------------------------------------
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix list" })
map("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location list" })
map("n", "]q", "<cmd>cnext<cr>zz", { desc = "Next quickfix" })
map("n", "[q", "<cmd>cprev<cr>zz", { desc = "Prev quickfix" })

-- ---------------------------------------------------------------------------
-- Toggles
-- ---------------------------------------------------------------------------
map("n", "<leader>uw", function()
  vim.wo.wrap = not vim.wo.wrap
end, { desc = "Toggle wrap" })
map("n", "<leader>us", function()
  vim.wo.spell = not vim.wo.spell
end, { desc = "Toggle spell" })
map("n", "<leader>ul", function()
  vim.wo.relativenumber = not vim.wo.relativenumber
end, { desc = "Toggle relative number" })
map("n", "<leader>uu", "<cmd>Undotree<cr>", { desc = "Undo tree (built-in)" })

-- ---------------------------------------------------------------------------
-- Misc
-- ---------------------------------------------------------------------------
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New file" })
map("n", "<leader>cy", function()
  local p = vim.fn.expand("%:p")
  vim.fn.setreg("+", p)
  vim.notify(p)
end, { desc = "Copy file path" })

-- Terminal: escape back to normal mode, and window nav from inside a terminal
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Terminal normal mode" })
map("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Window left" })
map("t", "<C-j>", "<C-\\><C-n><C-w>j", { desc = "Window down" })
map("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Window up" })
map("t", "<C-l>", "<C-\\><C-n><C-w>l", { desc = "Window right" })
