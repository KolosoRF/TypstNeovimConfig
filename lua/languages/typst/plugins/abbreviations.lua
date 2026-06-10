local typst_utils = require("utils.typst")
local M = {}

function M.open()
  local path = typst_utils.get_toml_value("acronyms")
  if not path then return end
  local entries = typst_utils.parse_acronyms_csv(path)
  local items = {}
  for _, entry in ipairs(entries) do
    table.insert(items, {
      text = entry.short .. " " .. entry.long,
      label = string.format("%-15s │ %s", entry.short, entry.long),
      value = entry.short,
    })
  end

  require("snacks").picker.pick({
    -- ...
    source = "typst_abbreviations",
    items = items,
    prompt = "Abbreviations> ",
    layout = "select",
    confirm = function(picker, item)
      picker:close()
      if item then
        local text = '#ac("' .. item.value .. '")'
        local cursor = vim.api.nvim_win_get_cursor(0)
        vim.api.nvim_buf_set_text(0, cursor[1] - 1, cursor[2], cursor[1] - 1, cursor[2], { text })
      end
    end,
  })
end

function M.add()
  local path = typst_utils.get_toml_value("acronyms")
  if not path then
    vim.notify("Could not find 'acronyms' path in typst.toml", vim.log.levels.WARN)
    return
  end

  vim.ui.input({ prompt = "Short version: " }, function(short)
    if not short or short == "" then return end
    vim.schedule(function()
      vim.ui.input({ prompt = "Long version: " }, function(long)
        if not long or long == "" then return end
        local line = string.format("%s,%s", short, long)
        local file = io.open(path, "a")
        if file then
          file:write(line .. "\n")
          file:close()
          vim.notify("Added abbreviation: " .. short .. " -> " .. long, vim.log.levels.INFO)
        end
      end)
    end)
  end)
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function()
    vim.keymap.set("n", "<leader>ta", M.open, { buffer = true, desc = "Insert Acronym" })
    vim.keymap.set("n", "<leader>an", M.add, { buffer = true, desc = "Add New Acronym" })
  end,
})

return M
