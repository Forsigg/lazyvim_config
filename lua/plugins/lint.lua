return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        markdownlint = {
          args = { "--disable", "MD013", "--" },
        },
        marksman = {
          args = { "--disable", "MD013", "--" }
        }
      },
    },
  },
}
