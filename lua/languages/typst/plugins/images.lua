local typst_utils = require("utils.typst")
local M = {}

function M.open()
  local images_dir = typst_utils.get_toml_value("images")
  if not images_dir or vim.fn.isdirectory(images_dir) == 0 then return end
  
  local files = vim.fn.readdir(images_dir)
  local items = {}
  for _, file in ipairs(files) do
    if file:lower():match("%.png$") or file:lower():match("%.jpg$") or file:lower():match("%.jpeg$") 
       or file:lower():match("%.pdf$") or file:lower():match("%.svg$") or file:lower():match("%.webp$") then
      table.insert(items, {
        text = file,
        file = (images_dir:match("/$") and images_dir or (images_dir .. "/")) .. file,
      })
    end
  end

  require("snacks").picker.pick({
    source = "typst_images",
    items = items,
    prompt = "Images> ",
    layout = "vertical",
    preview = "file",
    confirm = function(picker, item)
      picker:close()
      if item then
        local label = item.text:match("^([^%.]+)") or item.text
        label = label:gsub("%s+", "-"):gsub("[^%w%-]", ""):lower()
        local text = {
          "#diss_abb(",
          '  image("../abbildungen/' .. item.text .. '"),',
          '  [caption],',
          '  "short_caption",',
          '  <fig-' .. label .. '>,',
          ")",
        }
        local cursor = vim.api.nvim_win_get_cursor(0)
        vim.api.nvim_buf_set_text(0, cursor[1] - 1, cursor[2], cursor[1] - 1, cursor[2], text)
      end
    end,
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function()
    vim.keymap.set("n", "<leader>ti", M.open, { buffer = true, desc = "Insert Image" })
  end,
})

return M
