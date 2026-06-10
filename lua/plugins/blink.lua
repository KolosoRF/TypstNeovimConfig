vim.pack.add({
  { src = "https://github.com/Saghen/blink.lib" },
  { src = "https://github.com/Saghen/blink.cmp" },
})


require("blink.cmp").setup({
  keymap = {
    preset = "default",
    ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-e>"]     = { "hide", "fallback" },
    ["<CR>"]      = { "accept", "fallback" },

    ["<Tab>"]     = { "snippet_forward", "fallback" },
    ["<S-Tab>"]   = { "snippet_backward", "fallback" },

    ["<C-k>"]     = { "select_prev", "fallback" },
    ["<C-j>"]     = { "select_next", "fallback" },

    ["<C-b>"]     = { "scroll_documentation_up", "fallback" },
    ["<C-f>"]     = { "scroll_documentation_down", "fallback" },
  },

  appearance = {
    use_nvim_cmp_as_default = false,
    nerd_font_variant = "mono",
  },

  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },

    ghost_text = {
      enabled = true,
    },

    menu = {
      border = "rounded",
      draw = {
        columns = {
          { "label", "label_description", gap = 1 },
          { "kind_icon", "kind", gap = 1 },
        },
      },
    },
  },

  sources = {
    default = { "lsp", "path", "snippets", "buffer" },

    providers = {
      lsp = {
        name = "LSP",
        module = "blink.cmp.sources.lsp",
        score_offset = 10,
      },

      path = {
        name = "Path",
        module = "blink.cmp.sources.path",
        score_offset = 3,
        opts = {
          trailing_slash = false,
          label_trailing_slash = true,
          show_hidden_files_by_default = false,
        },
      },

      snippets = {
        name = "Snippets",
        module = "blink.cmp.sources.snippets",
        score_offset = 5,
      },

      buffer = {
        name = "Buffer",
        module = "blink.cmp.sources.buffer",
        score_offset = -5,
        opts = {
          get_bufnrs = function()
            return { vim.api.nvim_get_current_buf() }
          end,
        },
      },
    },
  },

  fuzzy = {
    implementation = "prefer_rust",
  },

  signature = {
    enabled = true,
    window = {
      border = "rounded",
    },
  },
})
