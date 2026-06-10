vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig" },
})

local lspconfig = require("lspconfig")

local on_attach = function(_, bufnr)
  local opts = { buffer = bufnr, silent = true }
  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
  vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
  vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
end

lspconfig.tinymist.setup({
  on_attach = on_attach,
  offset_encoding = "utf-8",
  root_markers = { "typst.toml", "main.typ", ".git" },
  settings = {
    projectResolution = "lockDatabase",
    exportPdf = "never",
    formatterMode = "typstyle"
  }
})
