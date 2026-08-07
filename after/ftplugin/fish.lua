vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
vim.opt_local.expandtab = true
-- fish comments are '#'; the default commentstring is already correct, but
-- being explicit keeps `gc` working even when the ftplugin order changes.
vim.opt_local.commentstring = "# %s"
