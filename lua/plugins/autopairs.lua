vim.pack.add({
    'https://github.com/windwp/nvim-autopairs',
})

local autopairs = require("nvim-autopairs")

autopairs.setup({
    check_ts = true,
    disable_filetype = { "TelescopePrompt", "spectre_panel" },
})

local Rule = require('nvim-autopairs.rule')
local cond = require('nvim-autopairs.conds')

autopairs.add_rules({
  Rule("$", "$", "typst")
    :with_pair(cond.not_after_regex("[$]"))
    :with_move(function(opts)
        return opts.char == "$"
    end)
})
