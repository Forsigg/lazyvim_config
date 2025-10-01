local settings = require("config.settings")

return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      racket_langserver = {},
      pyright = {
        settings = {
          python = {
            analysis = {
              -- Using Ruff import organizer
              disableOrganizeImports = true,
              autoSearchPaths = true,
              autoImportCompletions = true,
              diagnosticMode = "openFilesOnly",
              typeCheckingMode = "standard",
              useLibraryCodeForTypes = true,
              extraPaths = settings.PYTHON_PATHS,
            },
          },
        },
      },
    },
  },
}
