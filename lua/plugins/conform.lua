return {
  'stevearc/conform.nvim',
  opts = {
    formatters_by_ft = {
      python = { 'ruff' }
    },
    formatters = {
      ruff = {
        arg = {
          "--config /home/aberkhmiller/.config/nvim/ruff.toml",
        }
      }
    }
  }
}
