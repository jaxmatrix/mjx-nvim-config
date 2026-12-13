-- pvm profile: the Ubuntu dev box, used over SSH as the main workstation.
--
-- Selected via NVIM_PROFILE=pvm (set in ~/dotfiles/fish/hosts/pvm-vm.fish).
-- Unlike the generic `ssh` profile this keeps the full feature set: the link
-- is a low-latency LAN/NetBird hop, so repaint cost is not a concern.
-- Clipboard still goes over OSC 52 (core/options.lua keys that on env.is_ssh).

local M = {}

--- Plugin names (the repo's basename) to skip entirely on this profile.
M.disable = {}

--- Runs after lazy.nvim has been set up. Use for option overrides.
function M.setup() end

return M
