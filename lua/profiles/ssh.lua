-- SSH profile: selected automatically when $SSH_TTY / $SSH_CONNECTION is set.
--
-- Over a remote link every redraw costs a round trip, so this strips the
-- effects that repaint constantly and drops plugins that shell out to tools
-- which usually are not installed on the far end.

local M = {}

M.disable = {
  "octo.nvim", -- needs `gh` authenticated on the remote host
  "emoji.nvim", -- terminal emoji rendering over SSH is unreliable
}

function M.setup()
  vim.opt.cursorline = false -- repaints the whole line on every cursor move
  vim.opt.relativenumber = false -- repaints the entire gutter on every cursor move
  vim.opt.updatetime = 500 -- fewer CursorHold round trips
  vim.opt.timeoutlen = 500
  vim.opt.synmaxcol = 200
  vim.g.lualine_minimal = true -- plugins/ui.lua reads this and drops the fancy sections
end

return M
