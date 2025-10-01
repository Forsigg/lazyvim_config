return {
  "folke/noice.nvim",
  lazy = true,
  dependencies = {
    -- if you lazy-load any plugin below, make sure to add proper `module="..."` entries
    "MunifTanjim/nui.nvim", -- OPTIONAL:
    --   `nvim-notify` is only needed, if you want to use the notification view.
    --   If not available, we use `mini` as the fallback
    "rcarriga/nvim-notify",
  },

  opts = {
    lsp = {
      hover = {
        enabled = true,
      },
      signature = {
        enabled = false,
        auto_open = {
          enabled = false,
        },
      },
    },

    presets = {
      command_palette = {
        views = {
          cmdline = {
            position = {
              row = "50%",
              col = "50%",
            },
            size = {
              min_width = 60,
              width = "auto",
              height = "auto",
            },
          },
          cmdline_popup = {
            position = {
              row = "50%",
              col = "50%",
            },
            size = {
              min_width = 60,
              width = "auto",
              height = "auto",
            },
          },
          popup = {
            position = {
              row = "50%",
              col = "50%",
            },
            size = {
              min_width = 60,
              width = "auto",
              height = "auto",
            },
          },

          confirm = {
            position = {
              row = "50%",
              col = "50%",
            },
            size = {
              min_width = 60,
              width = "auto",
              height = "auto",
            },
          },

          popupmenu = {
            position = {
              row = "50%",
              col = "50%",
            },
            size = {
              min_width = 60,
              width = "auto",
              height = "auto",
            },
          },
        },
      },
    },

    routes = {
      { view = "notify", filter = { event = "msg_showmode" } },
      {
        filter = { event = "msg_show", kind = "", find = "записано" },
        opts = { skip = true },
      },

      {
        filter = { event = "cmdline", kind = "", find = ":w" },
        opts = { skip = true },
      },
    },
  },
}
