vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("UserConfig", { clear = true }),
	pattern = { "markdown", "text", "gitcommit", "typst" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
		
		vim.opt_local.colorcolumn = "80"
	end,
})

