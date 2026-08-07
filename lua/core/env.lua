-- Environment detection.
--
-- Everything here is lazy + cached. Nothing in this module shells out at startup;
-- the expensive lookups (venv discovery, node_modules walks) only run the first
-- time an LSP/formatter actually asks for them, and the answer is memoised per
-- project root until :cd changes.
--
-- Consumers:
--   lsp/basedpyright.lua, lsp/ruff.lua      -> M.python()
--   lua/plugins/format.lua, lint.lua        -> M.node_bin(), M.has_config()
--   lua/core/lazy.lua                       -> M.profile

local uv = vim.uv

local M = {}

--- True when this session is over SSH.
M.is_ssh = (vim.env.SSH_TTY or vim.env.SSH_CONNECTION or vim.env.SSH_CLIENT) ~= nil

--- True when running inside a container.
M.in_container = uv.fs_stat("/.dockerenv") ~= nil or uv.fs_stat("/run/.containerenv") ~= nil or vim.env.container ~= nil

--- Machine/context profile. Override with NVIM_PROFILE=<name>.
--- Resolves to a file in lua/profiles/<name>.lua.
M.profile = vim.env.NVIM_PROFILE or (M.is_ssh and "ssh") or "default"

--- Markers that identify a project root, most specific first.
M.root_markers = {
  ".git",
  "pyproject.toml",
  "setup.py",
  "setup.cfg",
  "requirements.txt",
  "package.json",
  "deno.json",
  "Cargo.toml",
  "go.mod",
  "go.work",
  ".luarc.json",
  "Makefile",
}

-- ---------------------------------------------------------------------------
-- Project root
-- ---------------------------------------------------------------------------

local root_cache = {}

--- Project root for a buffer, cached per directory.
--- Falls back to the buffer's own directory, then cwd.
---@param bufnr integer?
---@return string
function M.root(bufnr)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  local name = vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_get_name(bufnr) or ""
  local start = name ~= "" and vim.fs.dirname(name) or uv.cwd()

  if root_cache[start] then
    return root_cache[start]
  end

  local found = vim.fs.root(start, M.root_markers) or start or uv.cwd()
  root_cache[start] = found
  return found
end

-- ---------------------------------------------------------------------------
-- Project config detection
-- ---------------------------------------------------------------------------

--- Does the project root contain any of these files?
--- Used to gate optional linters/formatters (eslint, stylelint, biome) so they
--- never fire -- and never error -- in a repo that does not use them.
---@param bufnr integer?
---@param names string[]
---@return boolean
function M.has_config(bufnr, names)
  local root = M.root(bufnr)
  for _, n in ipairs(names) do
    if uv.fs_stat(root .. "/" .. n) then
      return true
    end
  end
  return false
end

-- ---------------------------------------------------------------------------
-- Node: prefer the project's pinned binary over the global one
-- ---------------------------------------------------------------------------

--- Resolve a node tool, preferring node_modules/.bin walking up from the buffer.
--- This is why formatting here matches what CI produces.
---@param name string
---@param bufnr integer?
---@return string
function M.node_bin(name, bufnr)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  local bufname = vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_get_name(bufnr) or ""
  local start = bufname ~= "" and vim.fs.dirname(bufname) or uv.cwd()

  for dir in vim.fs.parents(start .. "/x") do
    local candidate = dir .. "/node_modules/.bin/" .. name
    if uv.fs_stat(candidate) then
      return candidate
    end
    -- stop climbing past the project root
    if dir == "/" or uv.fs_stat(dir .. "/.git") then
      break
    end
  end

  return name -- fall back to $PATH
end

-- ---------------------------------------------------------------------------
-- Python: find the interpreter this project actually uses
-- ---------------------------------------------------------------------------

local python_cache = {}

local function exists(p)
  return p and p ~= "" and uv.fs_stat(p) ~= nil and p or nil
end

local function run(cmd)
  local ok, out = pcall(vim.fn.system, cmd)
  if not ok or vim.v.shell_error ~= 0 then
    return nil
  end
  return vim.trim(out)
end

--- Resolve the Python interpreter for a buffer's project.
--- Order: $VIRTUAL_ENV -> $CONDA_PREFIX -> .venv -> venv -> .env -> uv -> poetry
---        -> pyenv -> python3 on $PATH
---@param bufnr integer?
---@return string
function M.python(bufnr)
  local root = M.root(bufnr)
  if python_cache[root] then
    return python_cache[root]
  end

  local found = exists(vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV .. "/bin/python")
    or exists(vim.env.CONDA_PREFIX and vim.env.CONDA_PREFIX .. "/bin/python")
    or exists(root .. "/.venv/bin/python")
    or exists(root .. "/venv/bin/python")
    or exists(root .. "/.env/bin/python")

  -- Only shell out if the cheap filesystem checks came up empty.
  if not found and vim.fn.executable("uv") == 1 and uv.fs_stat(root .. "/pyproject.toml") then
    found = exists(run({ "uv", "python", "find", "--project", root }))
  end
  if not found and vim.fn.executable("poetry") == 1 and uv.fs_stat(root .. "/poetry.lock") then
    local venv = run({ "poetry", "env", "info", "-p", "-C", root })
    found = exists(venv and venv .. "/bin/python")
  end
  if not found and vim.fn.executable("pyenv") == 1 then
    found = exists(run({ "pyenv", "which", "python" }))
  end

  found = found or vim.fn.exepath("python3")
  if found == "" then
    found = "python3"
  end

  python_cache[root] = found
  return found
end

--- The venv directory (parent of bin/), or nil if the interpreter is a system one.
---@param bufnr integer?
---@return string?
function M.venv(bufnr)
  local py = M.python(bufnr)
  local bin = vim.fs.dirname(py)
  local dir = vim.fs.dirname(bin)
  if uv.fs_stat(dir .. "/pyvenv.cfg") then
    return dir
  end
  return nil
end

-- Project root can change under us on :cd; drop the caches.
vim.api.nvim_create_autocmd("DirChanged", {
  group = vim.api.nvim_create_augroup("env_cache_invalidate", { clear = true }),
  callback = function()
    root_cache = {}
    python_cache = {}
  end,
})

_G.Env = M -- convenient for :lua =Env.python()
return M
