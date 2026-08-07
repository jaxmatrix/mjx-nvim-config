-- Conventional commit widths, and start in insert mode on an empty message.
vim.opt_local.textwidth = 72
vim.opt_local.colorcolumn = "51,72" -- subject limit, body limit
vim.opt_local.spell = true
vim.opt_local.wrap = true

if vim.fn.line("$") == 1 and vim.fn.getline(1) == "" then
  vim.cmd("startinsert")
end
