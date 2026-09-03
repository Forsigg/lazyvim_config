return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {},
  }, -- Autopair brackets
  { "nvim-mini/mini.pairs", enabled = false },

  { "yamatsum/nvim-cursorline" }, -- Highliting words under cursor
  { "xiyaowong/virtcolumn.nvim" }, -- Line lngth column
  { "folke/todo-comments.nvim", dependencies = { "nvim-lua/plenary.nvim" }},

  { "lambdalisue/vim-suda" }
}
