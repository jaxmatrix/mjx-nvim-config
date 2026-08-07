-- Fast Neovim 0.12 config. Entry point only -- see lua/core/* for the real setup.
-- Docs: README.md (architecture, adding languages) and KEYBINDINGS.md (every mapping).

-- Byte-compile cache for Lua modules. Must be the first thing that runs.
vim.loader.enable()

if vim.fn.has("nvim-0.12") == 0 then
  vim.api.nvim_echo({ { "This config requires Neovim 0.12+", "ErrorMsg" } }, true, {})
  return
end

require("core.env")
require("core.options")
require("core.filetypes")
require("core.keymaps")
require("core.autocmds")
require("core.lazy")
