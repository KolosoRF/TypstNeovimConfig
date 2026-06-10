local git = require("utils.git")

vim.pack.add({
  'https://github.com/stevearc/oil.nvim',
})

local function get_field_name()
  return require("oil.constants").FIELD_NAME
end

require("oil.columns").register("git_status", {
  render = function(entry, conf, bufnr)
    local FIELD_NAME = get_field_name()
    local name = entry[FIELD_NAME]
    local oil = require("oil")
    local dir = oil.get_current_dir()

    if not dir or not name then
      return { "○ ", "Comment" }
    end

    local full_path = vim.fs.normalize(dir .. name)
    local status = git.get_file_status(full_path)

    if status == "uptodate"  then return { "● ", "GitStatusUpToDate"  } end
    if status == "changed"   then return { "● ", "GitStatusChanged"   } end
    if status == "untracked" then return { "● ", "GitStatusUntracked" } end
    if status == "ignored"   then return { "○ ", "GitStatusIgnored"   } end

    return { "  ", "Comment" }
  end,

  parse = function(line, conf)
    return line:match("^(%S+)%s+(.*)$")
  end,
})

require("oil").setup({
  default_file_explorer = true,
  columns = {
    "icon",
    "git_status",
  },
  view_options = {
    show_hidden = true,
  },
  win_options = {
    signcolumn = "yes:2",
  },
})

local c = _G.MoonflyColors or {}
vim.api.nvim_set_hl(0, "GitStatusUpToDate",  { fg = c.emerald  or "#36c692", bold = true })
vim.api.nvim_set_hl(0, "GitStatusChanged",   { fg = c.yellow   or "#e3c78a", bold = true })
vim.api.nvim_set_hl(0, "GitStatusUntracked", { fg = c.blue     or "#80a0ff", bold = true })
vim.api.nvim_set_hl(0, "GitStatusIgnored",   { fg = c.purple   or "#cf87e8", italic = true })

vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("OilAutoOpen", { clear = true }),
  callback = function()
    local bufname = vim.api.nvim_buf_get_name(0)
    if bufname == "" then return end
    local stats = vim.loop.fs_stat(bufname)
    if stats and stats.type == "directory" then
      require("oil").open()
    end
  end,
})
