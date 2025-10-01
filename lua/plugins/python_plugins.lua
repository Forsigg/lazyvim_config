return {
  -- f strings support
  {
    "roobert/f-string-toggle",
    opts = {
      key_binding = "<leader>fs",
    },
  },

  -- Generate docstrings
  {
    "kkoomen/vim-doge",
    run = ":call doge#install()",
    ft = { "python" },
    keys = {},
    lazy = true,
  },

  -- Virtual environment selector
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = { "neovim/nvim-lspconfig", "nvim-telescope/telescope.nvim", "mfussenegger/nvim-dap-python" },
    opts = {
      name = { ".venv", "venv" },
      auto_refresh = true,
      dap_enabled = true,
    },
    keys = {
      { "<leader>cv", "<cmd>VenvSelector<CR>" },
    },
  },
}
