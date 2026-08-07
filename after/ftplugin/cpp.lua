vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
vim.opt_local.cindent = true
vim.opt_local.commentstring = "// %s"
-- `->` and `::` are part of an identifier when jumping around C++ code.
vim.opt_local.iskeyword:append(":")
