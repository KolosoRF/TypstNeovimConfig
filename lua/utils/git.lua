local M = {}
local cached_branch = ""
local last_branch_check = 0
local cached_status = {}
local status_expiry = 2000

function M.get_branch()
  local now = vim.uv.now()
  if now - last_branch_check > 5000 then
    cached_branch = vim.fn.system("git branch --show-current 2>/dev/null | tr -d '\n'")
    last_branch_check = now
  end
  return cached_branch
end

function M.get_file_status(file_path)
  if not file_path or file_path == "" then return "" end

  local now = vim.uv.now()
  local cached = cached_status[file_path]

  if not cached or (now - cached.time > status_expiry) then
    local abs_path = vim.fn.fnamemodify(file_path, ":p")
    local output = vim.fn.system(
      "git -C " .. vim.fn.shellescape(vim.fn.fnamemodify(abs_path, ":h"))
      .. " status --porcelain --ignored "
      .. vim.fn.shellescape(abs_path)
      .. " 2>/dev/null"
    )
    local code = output:sub(1, 2)
    cached = { code = code, time = now }
    cached_status[file_path] = cached
  end

  local s = cached.code
  if s == "" then
    return M.get_branch() ~= "" and "uptodate" or ""
  end

  local x = s:sub(1, 1)
  local y = s:sub(2, 2)

  if x == "!" and y == "!" then return "ignored"
  elseif x == "?" and y == "?" then return "untracked"
  elseif x:match("[MTARCD]") or y:match("[MTARCD]") then return "changed"
  end

  return "uptodate"
end

return M
