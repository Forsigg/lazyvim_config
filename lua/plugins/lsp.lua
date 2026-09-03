local settings = require("config.settings")

local function locations(method, source, title)
  local buf = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()
  local clients = vim.lsp.get_clients({ bufnr = buf, method = method })
  if #clients == 0 then
    vim.notify("No LSP client supports " .. title:lower(), vim.log.levels.WARN)
    return
  end

  vim.lsp.buf_request_all(buf, method, function(client)
    local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
    if method == "textDocument/references" then
      params.context = { includeDeclaration = true }
    end
    return params
  end, function(results)
    local unique = {}
    local items = {}

    for client_id, response in pairs(results) do
      local client = vim.lsp.get_client_by_id(client_id)
      if client and response.result then
        local result = vim.islist(response.result) and response.result or { response.result }
        for _, location in ipairs(vim.lsp.util.locations_to_items(result, client.offset_encoding)) do
          local key = table.concat({
            location.filename,
            location.lnum,
            location.col,
            location.end_lnum or location.lnum,
            location.end_col or location.col,
          }, ":")
          if not unique[key] then
            unique[key] = true
            items[#items + 1] = {
              text = location.filename .. " " .. location.text,
              file = location.filename,
              pos = { location.lnum, location.col - 1 },
              end_pos = location.end_lnum and location.end_col and { location.end_lnum, location.end_col - 1 } or nil,
              line = location.text,
            }
          end
        end
      end
    end

    Snacks.picker.pick(source, {
      title = title,
      finder = function()
        return items
      end,
    })
  end)
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = {
        enabled = true,
        exclude = { "python", "cs" },
      },
      servers = {
        ["*"] = {
          keys = {
            {
              "gd",
              function()
                locations("textDocument/definition", "lsp_definitions", "Definitions")
              end,
              desc = "Goto Definition",
            },
            {
              "gr",
              function()
                locations("textDocument/references", "lsp_references", "References")
              end,
              nowait = true,
              desc = "References",
            },
            {
              "gD",
              function()
                locations("textDocument/declaration", "lsp_definitions", "Declarations")
              end,
              desc = "Goto Declaration",
            },
            {
              "gI",
              function()
                locations("textDocument/implementation", "lsp_implementations", "Implementations")
              end,
              desc = "Goto Implementation",
            },
          },
        },
        -- Racket
        racket_langserver = {},
        -- GDScript
        gdscript = {},
        -- Dart
        dartls = {
          cmd = { "dart", "language-server", "--protocol=lsp" },
        },
        -- Python
        ruff = {},
        basedpyright = {
          settings = {
            basedpyright = {
              useLibraryCodeForTypes = true,
              openFilesOnly = true,
              disableOrganizeImports = true,
              analysis = {
                autoSearchPaths = true,
                autoImportCompletions = true,
                diagnosticMode = "openFilesOnly",
                typeCheckingMode = "standard",
                -- extraPaths = settings.PYTHON_PATHS,
              },
            },
          },
        },

        pyright = {
          enable = false,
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

        omnisharp = {
          enable_roslyn_analyzers = true,
          organize_imports_on_format = true,
          enable_import_completion = true,
        },
      },
    },
  },

  -- MasonLSP
  {
    "mason-org/mason.nvim",
    opts = {
      registries = {
        "github:mason-org/mason-registry",
        "github:Crashdummyy/mason-registry",
      },
    },
  },

  -- C#
  {
    "seblyng/roslyn.nvim",
    enabled = vim.fn.has("nvim-0.12") == 1,
    ---@module 'roslyn.config'
    ---@type RoslynNvimConfig
    opts = {
      -- your configuration comes here; leave empty for default settings
    },
  },
}
