return {
  { "saghen/blink.compat" },
  {
    "saghen/blink.cmp",
    event = { "InsertEnter", "CmdLineEnter" },

  ---@module 'blink.cmp'
  ---@type blink.cmp.Config
    opts = {
      snippets = {
        expand = function(snippet)
          return LazyVim.cmp.expand(snippet)
        end,
      },
      appearance = {
        use_nvim_cmp_as_default = false,
        nerd_font_variant = "mono",
      },
      signature = {
        enabled = true,
        trigger = {
          enabled = true,
          show_on_keyword = false,
          show_on_trigger_character = true,
          show_on_insert = false,
          show_on_insert_on_trigger_character = true,
        },
        window = {
          border = 'rounded',
          treesitter_highlighting = true,
          show_documentation = false,
          scrollbar = true,
          max_width = 70,
        }
      },
      completion = {
        list = {
          selection = { auto_insert = true, preselect = false },
        },
        accept = {
          auto_brackets = {
            enabled = true,
          },
        },
        menu = {
          draw = {
            treesitter = { "lsp" },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
        ghost_text = {
          enabled = vim.g.ai_cmp,
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        compat = { "conjure" },
      },

      cmdline = {
        enabled = true,
        keymap = { preset = "inherit" },
        sources = { "buffer", "cmdline" },
        completion = {
          list = {
            selection = {
              preselect = false,
            },
          },
          menu = { auto_show = true },
        },
      },

      keymap = {
        preset = "enter",
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        ["<C-Tab>"] = { "show", "hide" },
      },
    },
  },
}
