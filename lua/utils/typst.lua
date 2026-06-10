local M = {}

function M.get_root()
  local root = vim.fs.root(0, "typst.toml")
  return root and vim.fn.simplify(root) or nil
end

function M.get_main_file()
  local root = M.get_root()
  if not root then return nil, nil end
  
  local main_val = M.get_toml_value("main")
  return main_val, root
end

function M.get_toml_value(key)
  local root = M.get_root()
  if not root then return nil end
  
  local toml_path = root .. "/typst.toml"
  if vim.fn.filereadable(toml_path) == 0 then return nil end
  
  local lines = vim.fn.readfile(toml_path)
  for _, line in ipairs(lines) do
    local pattern = key .. '%s*=%s*["\']([^"\']+)["\']'
    local val = line:match(pattern)
    if val then
      val = val:gsub("^~", os.getenv("HOME"))
      
      if val:match("^/") then
        return vim.fn.simplify(val)
      end

      return vim.fn.simplify(root .. "/" .. val)
    end
  end
  return nil
end

function M.parse_acronyms_csv(path)
  local entries = {}
  if not path or vim.fn.filereadable(path) == 0 then return entries end
  local lines = vim.fn.readfile(path)
  local start_idx = 1
  if lines[1] and lines[1]:find("short") and lines[1]:find("long") then
    start_idx = 2
  end
  for i = start_idx, #lines do
    local short, long = lines[i]:match("([^,]+),(.+)")
    if short and long then
      table.insert(entries, { short = vim.trim(short), long = vim.trim(long) })
    end
  end
  return entries
end

-- [[ Bib Parsing adapted from https://github.com/breezykermo/nixos/tree/main]]
local function parse_bibtex_fields(entry_content)
  local fields = {}
  local i = 1
  local len = #entry_content
  while i <= len do
    local field_start, field_end, field_name = entry_content:find("(%w+)%s*=%s*", i)
    if not field_start then break end
    i = field_end + 1
    if i > len then break end
    local delimiter = entry_content:sub(i, i)
    local field_value = nil
    if delimiter == "{" then
      local brace_depth = 1
      local value_start = i + 1
      i = i + 1
      while i <= len and brace_depth > 0 do
        local char = entry_content:sub(i, i)
        if char == "{" then brace_depth = brace_depth + 1
        elseif char == "}" then brace_depth = brace_depth - 1 end
        i = i + 1
      end
      if brace_depth == 0 then field_value = entry_content:sub(value_start, i - 2) end
    elseif delimiter == '"' then
      local value_start = i + 1
      i = i + 1
      while i <= len do
        if entry_content:sub(i, i) == '"' then
          field_value = entry_content:sub(value_start, i - 1)
          i = i + 1
          break
        end
        i = i + 1
      end
    else i = i + 1 end
    if field_value then
      field_value = field_value:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
      fields[field_name:lower()] = field_value
    end
  end
  return fields
end

function M.parse_bibtex_file(filepath)
  local file = io.open(filepath, "r")
  if not file then return {} end
  local content = file:read("*all")
  file:close()
  local entries = {}
  local i = 1
  local len = #content
  while i <= len do
    local entry_start, entry_header_end, entry_type, entry_key = content:find("@(%w+)%s*{%s*([^,%s]+)%s*,", i)
    if not entry_start then break end
    local brace_start = content:find("{", entry_start, true)
    if not brace_start then break end
    local brace_depth = 1
    local j = brace_start + 1
    while j <= len and brace_depth > 0 do
      local char = content:sub(j, j)
      if char == "{" then brace_depth = brace_depth + 1
      elseif char == "}" then brace_depth = brace_depth - 1 end
      j = j + 1
    end
    if brace_depth == 0 then
      local entry_content = content:sub(entry_header_end + 1, j - 2)
      table.insert(entries, {
        type = entry_type:lower(),
        key = entry_key,
        fields = parse_bibtex_fields(entry_content)
      })
    end
    i = j
  end
  return entries
end

function M.clean_bibtex_value(value)
  if not value then return value end
  value = value:gsub("^{(.*)}$", "%1")
  value = value:gsub("{([^}]+)}", "%1")
  return value
end

return M
