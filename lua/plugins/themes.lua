-- Change color of docstring to green (default string literal color)
vim.api.nvim_set_hl(0, "@string.documentation.python", { link = "String" } )

return {
  "folke/tokyonight.nvim",
  opts = {
    transparent = true,
    styles = {
      sidebars = "transparent",
      floats = "transparent",
    },
  },
}
