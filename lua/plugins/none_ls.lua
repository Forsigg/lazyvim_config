local none_ls = require("null-ls")
local u = require("null-ls.utils")
require("config.code_actions")

vim.lsp.handlers["textDocument/codeAction"] = nil

return {
  "nvimtools/none-ls.nvim",
  opts = function(_, opts)
    opts.debug = false
    -- root_dir: ищем маркеры или fallback на cwd
    opts.root_dir = u.root_pattern(".git")
    -- источники
    opts.sources = {
      none_ls.builtins.code_actions.gitsigns,
      none_ls.builtins.formatting.stylua,
    }
  end,
}
