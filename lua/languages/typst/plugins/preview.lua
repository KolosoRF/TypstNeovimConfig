vim.pack.add({
  { src = "https://github.com/chomosuke/typst-preview.nvim" },
})

require("typst-preview").setup({
  get_main_file = function()
    local typst_utils = require("utils.typst")
    local main_file, _ = typst_utils.get_main_file()
    return main_file
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function()
    vim.keymap.set("n", "<leader>tp", ":TypstPreview<CR>", { 
      buffer = true, 
      desc = "Typst Preview", 
      silent = true 
    })
  end,
})
