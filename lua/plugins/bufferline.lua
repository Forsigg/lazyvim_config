return {
  "akinsho/bufferline.nvim",
  dependencied = { "nvim/tree/nvim-web-devicons" },
  opts = {
    options = {
      always_show_bufferline = true,
      buffer_close_icon = "",
      mode = "buffers",
      offsets = {
        {
          filetype = "neo-tree",
          text = "File Explorer",
          separator = true,
          padding = 1,
        },
      },
      diagnostics = "nvim_lsp",
      indicator = {
        icon = "  ", -- this should be omitted if indicator style is not 'icon'
        style = "icon",
      },
      -- separator_style = "slope"
    },
  },
}
