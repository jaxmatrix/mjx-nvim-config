-- Default profile: local workstation, full feature set.
--
-- Selected when NVIM_PROFILE is unset and the session is not over SSH.
-- Copy this file to lua/profiles/<hostname>.lua and run `NVIM_PROFILE=<hostname> nvim`
-- (or export it in your shell rc) to get a machine-specific variant.

local M = {}

--- Plugin names (the repo's basename) to skip entirely on this profile.
M.disable = {}

--- Runs after lazy.nvim has been set up. Use for option overrides.
function M.setup() end

return M
