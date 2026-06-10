--[[ Adapated from https://github.com/radleylewis/nvim-lite ]]

local git = require("utils.git")

local function get_mode_info()
  local colors = _G.MoonflyColors or {}
  local mode = vim.fn.mode()
  
  local mode_map = {
    n = { name = "Normal", color = colors.blue or "#80a0ff" },
    i = { name = "Insert", color = colors.emerald or "#36c692" },
    v = { name = "Visual", color = colors.crimson or "#ff5189" },
    V = { name = "Visual", color = colors.crimson or "#ff5189" },
    ["\22"] = { name = "Visual", color = colors.crimson or "#ff5189" },
    c = { name = "Command", color = colors.purple or "#cf87e8" },
    R = { name = "Replace", color = colors.yellow or "#e3c78a" },
    r = { name = "Replace", color = colors.yellow or "#e3c78a" },
    t = { name = "Terminal", color = colors.emerald or "#36c692" },
  }
  
  local info = mode_map[mode] or { name = "Normal", color = colors.blue or "#80a0ff" }
  vim.api.nvim_set_hl(0, "StatuslineMode" .. info.name, { fg = colors.bg or "#080808", bg = info.color, bold = true })

  local modes = {
    n = "   NORMAL", i = "   INSERT", v = "   VISUAL", V = "   V-LINE",
    ["\22"] = "   V-BLOCK", c = "   COMMAND", s = "   SELECT",
    S = "   S-LINE", ["\19"] = "   S-BLOCK", R = "   REPLACE",
    r = "   REPLACE", ["!"] = "   SHELL", t = "   TERMINAL",
  }
  
  local text = modes[mode] or ("  " .. mode)
  return string.format("%%#StatuslineMode%s#%s ", info.name, text)
end

local function get_file_type()
  local ft = vim.bo.filetype
  if ft == "" or ft == "oil" then return "" end
  
  local icon, hl = require("mini.icons").get("filetype", ft)
  if not icon then icon = "󰈙" end
  
  -- We use %#StatusLine# here to reset background if the icon has its own
  return string.format("%%#%s#%s%%#StatusLine# %s ", hl, icon, ft)
end

local function format_git_status()
  local status = git.get_file_status(vim.fn.expand("%"))
  local hl = ""
  if status == "uptodate" then hl = "GitStatusUpToDate"
  elseif status == "changed" then hl = "GitStatusChanged"
  elseif status == "untracked" then hl = "GitStatusUntracked"
  elseif status == "ignored" then hl = "GitStatusIgnored"
  end
  
  if hl ~= "" then
    return string.format("%%#%s#%s%%#StatusLine#", hl, (status == "ignored" and "○ " or "● "))
  end
  return ""
end

function _G.render_statusline()
  local ft = vim.bo.filetype
  local res = { get_mode_info(), "%#StatusLine#" }

  if ft == "oil" then
    local ok, oil = pcall(require, "oil")
    local dir = ok and oil.get_current_dir() or ""
    if dir ~= "" then
      dir = dir:gsub("^oil://", "")
      dir = vim.fn.fnamemodify(dir, ":.")
      table.insert(res, " ~/" .. dir)
    else
      table.insert(res, " 󰝰 Oil")
    end
  else
    table.insert(res, " %f ")
    table.insert(res, format_git_status())
    table.insert(res, "%h%r")
  end

  table.insert(res, "%=")
  table.insert(res, "%#StatuslineGit#")
  local branch = git.get_branch()
  if branch ~= "" then
    table.insert(res, "  " .. branch .. " ")
  end
  table.insert(res, "%#StatusLine#")
  
  if ft ~= "oil" then
    table.insert(res, "│ ")
    table.insert(res, get_file_type())
  end

  return table.concat(res)
end

vim.opt.statusline = "%!v:lua.render_statusline()"

vim.api.nvim_create_autocmd({ "ModeChanged", "BufWritePost", "BufEnter" }, {
  callback = function()
    vim.cmd("redrawstatus")
  end,
})
