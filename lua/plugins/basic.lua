return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {},
  }, -- Autopair brackets
  { "nvim-mini/mini.pairs", enabled = false },

  { "yamatsum/nvim-cursorline" }, -- Highliting words under cursor
  { "xiyaowong/virtcolumn.nvim" }, -- Line lngth column
  { "folke/todo-comments.nvim", dependencies = { "nvim-lua/plenary.nvim" } },

  { "lambdalisue/vim-suda" },

  { "kevinhwang91/nvim-bqf" },

  -- {"artemave/workspace-diagnostics.nvim"},

  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "lewis6991/async.nvim",
    },
    lazy = false,
    opts = {},
    config = function(_, opts)
      require("refactoring").setup(opts)
    end,
  },

  {
    "Wansmer/treesj",
    keys = { "<space>m", "<space>j", "<space>h" },
    dependencies = { "nvim-treesitter/nvim-treesitter" }, -- if you install parsers with `nvim-treesitter`
    config = function()
      require("treesj").setup({--[[ your config ]]
      })
    end,
  },

  { "tpope/vim-surround" },

  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Flash.Config
    opts = {},
    keys = {
      {
        "zf",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      -- { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      -- { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      -- { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      -- { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },

  -- For non English input keymaps
  {
    "Wansmer/langmapper.nvim",
    lazy = false,
    priority = 1, -- High priority is needed if you will use `autoremap()`
    config = function()
      require("langmapper").setup({--[[ your config ]]
      })
    end,
  },
}
