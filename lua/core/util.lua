-- Small helpers shared across the config. Loaded on demand, never at startup.

local M = {}

---@param bytes integer
---@return string
function M.human_size(bytes)
  local units = { "B", "KB", "MB", "GB" }
  local i = 1
  while bytes >= 1024 and i < #units do
    bytes = bytes / 1024
    i = i + 1
  end
  return ("%.1f %s"):format(bytes, units[i])
end

--- Run a git command in a directory and return trimmed stdout, or nil on failure.
---@param args string[]
---@param cwd string?
---@return string?
function M.git(args, cwd)
  local res = vim.system(vim.list_extend({ "git" }, args), { cwd = cwd or vim.uv.cwd(), text = true }):wait()
  if res.code ~= 0 then
    return nil
  end
  local out = vim.trim(res.stdout or "")
  return out ~= "" and out or nil
end

--- The repository's real default branch, e.g. "origin/main" or "origin/master".
--- Resolved from the remote HEAD rather than assuming "main", because guessing
--- wrong makes the PR diff silently compare against the wrong thing.
---@param cwd string?
---@return string?
function M.default_branch(cwd)
  local head = M.git({ "symbolic-ref", "--quiet", "refs/remotes/origin/HEAD" }, cwd)
  if head then
    return head:gsub("^refs/remotes/", "")
  end

  -- Remote HEAD is not always set locally; ask the remote, then fall back.
  local remote = M.git({ "remote", "show", "origin" }, cwd)
  if remote then
    local branch = remote:match("HEAD branch:%s*(%S+)")
    if branch then
      return "origin/" .. branch
    end
  end

  for _, candidate in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    if M.git({ "rev-parse", "--verify", "--quiet", candidate }, cwd) then
      return candidate
    end
  end
  return nil
end

--- True when the cwd is inside a git work tree.
function M.in_git_repo(cwd)
  return M.git({ "rev-parse", "--is-inside-work-tree" }, cwd) == "true"
end

return M
