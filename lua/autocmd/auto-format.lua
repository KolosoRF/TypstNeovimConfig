vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup,
  buffer = bufnr,
  callback = function()
    vim.lsp.buf.format()
  end,
})
