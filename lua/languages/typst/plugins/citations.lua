-- [[ Partially adapted from https://github.com/breezykermo/nixos/tree/main]]
local typst_utils = require("utils.typst")
local M = {}

function M.open()
  local bib_path = typst_utils.get_toml_value("bib_file")
  if not bib_path then return end
  local entries = typst_utils.parse_bibtex_file(bib_path)
  local items = {}
  for _, entry in ipairs(entries) do
    local author = typst_utils.clean_bibtex_value(entry.fields.author or "Unknown"):match("^([^,]+)") or "Unknown"
    local year = entry.fields.year or entry.fields.date or "????"
    local title = typst_utils.clean_bibtex_value(entry.fields.title or "No Title")
    
    local preview = string.format("# %s\n\n**Author:** %s\n**Year:** %s\n**Title:** %s", entry.key, author, year, title)

    table.insert(items, {
      text = entry.key,
      label = string.format("%-20s │ %s │ %s", entry.key, year, author),
      value = entry.key,
      preview = preview,
    })
  end

  require("snacks").picker.pick({
    source = "typst_citations",
    items = items,
    prompt = "Citations> ",
    layout = "vertical",
    preview = function(ctx)
      vim.bo[ctx.buf].modifiable = true
      vim.api.nvim_buf_set_lines(ctx.buf, 0, -1, false, vim.split(ctx.item.preview, "\n"))
      vim.bo[ctx.buf].modifiable = false
      vim.bo[ctx.buf].filetype = "markdown"
    end,
    confirm = function(picker, item)
      picker:close()
      if item then
        local text = "@" .. item.value
        local cursor = vim.api.nvim_win_get_cursor(0)
        vim.api.nvim_buf_set_text(0, cursor[1] - 1, cursor[2], cursor[1] - 1, cursor[2], { text })
      end
    end,
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function()
    vim.keymap.set("n", "<leader>tc", M.open, { buffer = true, desc = "Insert Citation" })
  end,
})

return M
