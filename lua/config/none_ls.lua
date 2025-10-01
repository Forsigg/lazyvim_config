local none_ls = require("null-ls")


none_ls.setup({
  sources = {
    none_ls.builtins.diagnostics.pydoclint.with({
      extra_args = { "--style=pep257" }
    })
  }
})
