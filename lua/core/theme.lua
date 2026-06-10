vim.opt.termguicolors = true

vim.pack.add({
  { src = "https://github.com/bluz71/vim-moonfly-colors", name = "moonfly" },
})

vim.cmd [[colorscheme moonfly]]

local colors = {
  bg = "#080808",
  statusline_bg = "#1c1c1c",
  white = "#bdbdbd",
  blue = "#80a0ff",
  emerald = "#36c692",
  crimson = "#ff5189",
  purple = "#cf87e8",
  yellow = "#e3c78a",
}

vim.api.nvim_set_hl(0, "GitStatusUpToDate", { fg = colors.emerald })
vim.api.nvim_set_hl(0, "GitStatusChanged",  { fg = colors.yellow })
vim.api.nvim_set_hl(0, "GitStatusUntracked", { fg = colors.crimson })
vim.api.nvim_set_hl(0, "GitStatusIgnored",   { fg = colors.blue })

_G.MoonflyColors = colors
