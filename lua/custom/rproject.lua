-- Shared R project helpers for the R language server and the interactive REPL.
local M = {}

---Root of the R project containing `bufnr`, or nil.
---@param bufnr integer
---@return string?
function M.root(bufnr)
  local markers = { '.Rbinary', 'renv.lock', 'DESCRIPTION', '.git', function(name) return name:match '%.Rproj$' ~= nil end }
  return vim.fs.root(bufnr, markers)
end

---R installations found on this machine (rig/Posit builds, system R, conda).
---@return string[]
function M.installed_binaries()
  local binaries = {}
  for _, pattern in ipairs {
    '/opt/R/*/bin/R', -- rig / Posit builds
    '/usr/lib64/R/bin/R', -- Fedora system R
    '/usr/lib/R/bin/R',
    '~/.local/share/rig/*/bin/R',
    '~/miniforge3/bin/R',
    '~/miniforge3/envs/*/bin/R', -- conda envs with r-base
  } do
    vim.list_extend(binaries, vim.fn.glob(pattern, false, true))
  end
  return binaries
end

local versions = {}
---Version of an R binary, e.g. '4.5.3' (cached), or nil if it can't be run.
---@param r_binary string
---@return string?
function M.version(r_binary)
  if versions[r_binary] == nil then
    local ok, result = pcall(function() return vim.system({ r_binary, '--version' }, { text = true }):wait() end)
    versions[r_binary] = ok and (result.stdout or ''):match 'R version (%d+%.%d+%.%d+)' or false
  end
  return versions[r_binary] or nil
end

---R binary for the project containing `dir`: the selected `.Rbinary`, otherwise an installed R matching
---`renv.lock` (exact version or same major.minor), otherwise nil.
---@param dir string
---@return string?
function M.binary(dir)
  local file = vim.fs.find('.Rbinary', { upward = true, path = dir, stop = vim.env.HOME })[1]
  if file then
    local line = (vim.fn.readfile(file, '', 1)[1] or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if line ~= '' then return vim.fn.expand(line) end
  end

  local lockfile = vim.fs.find('renv.lock', { upward = true, path = dir, stop = vim.env.HOME })[1]
  if not lockfile then return nil end
  local ok, lock = pcall(vim.json.decode, table.concat(vim.fn.readfile(lockfile), '\n'))
  local wanted = ok and type(lock) == 'table' and type(lock.R) == 'table' and lock.R.Version
  if type(wanted) ~= 'string' then return nil end
  local same_minor
  for _, r_binary in ipairs(M.installed_binaries()) do
    local version = M.version(r_binary)
    if version == wanted then return r_binary end
    if not same_minor and version and version:match '^%d+%.%d+' == wanted:match '^%d+%.%d+' then
      same_minor = r_binary
    end
  end
  return same_minor
end

---The project's renv library for `r_binary`, or nil when no restored library exists.
---@param root string
---@param r_binary string
---@return string?
function M.renv_library(root, r_binary)
  local major, minor = (M.version(r_binary) or ''):match '^(%d+)%.(%d+)'
  if not major then return nil end
  local version_dir = 'R-' .. major .. '.' .. minor
  local candidates = vim.fn.glob(root .. '/renv/library/*/' .. version_dir .. '/*', false, true)
  vim.list_extend(candidates, vim.fn.glob(root .. '/renv/library/' .. version_dir .. '/*', false, true))
  local best, best_count = nil, 0
  for _, dir in ipairs(candidates) do
    local count = #vim.fn.readdir(dir)
    if count > best_count then
      best, best_count = dir, count
    end
  end
  return best
end

return M
