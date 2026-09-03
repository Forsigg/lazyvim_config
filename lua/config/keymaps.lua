-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local wk = require("which-key")
local icons = require("nvim-web-devicons")
local custom_gitlab = require("config.gitlab")

local opts = { silent = true }

-- Jump into buffers
vim.keymap.set("n", "<Tab>", ":BufferLineCycleNext<CR>", opts)
vim.keymap.set("n", "<s-Tab>", ":BufferLineCyclePrev<CR>", opts)

-- LSP
vim.keymap.set("n", "<leader>cD", vim.diagnostic.setloclist, { desc = "Open diagnostics list" })
wk.add({"<leader>cD", desc="Open diagnostics for file", icon = icons.get_icon_by_filetype("python", {color = "#FFFF00"})})


-- Neotest
vim.keymap.set("n", "<leader>tr", ":Neotest run<CR>")
vim.keymap.set("n", "<leader>tR", ":lua require('neotest').run.run(vim.fn.getcwd())<CR>")
vim.keymap.set("n", "<leader>ts", ":Neotest summary<CR>")
vim.keymap.set("n", "<leader>to", ":Neotest output<CR>")
vim.keymap.set("n", "<leader>tO", ":Neotest output-panel<CR>")
vim.keymap.set("n", "<leader>tO", ":Neotest output-panel<CR>")
vim.keymap.set("n", "<leader>tn", ":Neotest jump next<CR>")
vim.keymap.set("n", "<leader>tN", ":Neotest jump prev<CR>")

-- watch keys for neotest
wk.add({"<leader>t", desc="Neotest", group="Neotest"})
wk.add({"<leader>tr", desc="Run nearest test"})
wk.add({"<leader>tR", desc="Run all tests"})
wk.add({"<leader>ts", desc="Open summary"})
wk.add({"<leader>to", desc="Output of current test"})
wk.add({"<leader>tO", desc="Output panel of test"})
wk.add({"<leader>tn", desc="Jump to next test"})
wk.add({"<leader>tN", desc="Jump to previous test"})


-- TODO Comments keymaps
vim.keymap.set("n", "<leader>ft", ":TodoTelescope<CR>")
wk.add({"<leader>ft", desc="Search Todo's"})


-- Telescope
vim.keymap.set("n", "<leader>/", function()
  require("telescope.builtin").live_grep({ cwd = LazyVim.root(), sorting_strategy = "ascending" })
end, { desc = "Grep project" })
vim.keymap.set("n", "<leader>r", function()
  require("telescope.builtin").resume({ sorting_strategy = "ascending" })
end, { desc = "Resume picker" })
wk.add({"<leader>r", desc = "Resume picker"})


-- watch keys for avante
wk.add({"<leader>a", desc="Avante", group="Avante", icon=""})

wk.add({"<leader>m", desc="Toggle list"})

-- Custom gitlab
wk.add({"<leader>gmc", desc="Open Gitlab MR comments"})
wk.add({"<leader>gmo", desc="Open Gitlab MR in browser"})
vim.keymap.set("n", "<leader>gmc", custom_gitlab.open_comments_quickfix)
vim.keymap.set("n", "<leader>gmo", custom_gitlab.open_merge_request)


-- Quickfix list
wk.add({"<leader>qo", desc="Open last quicklist"})
wk.add({"<leader>qo", desc="Close quicklist"})
vim.keymap.set("n", "<leader>qo", ":copen<CR>")
vim.keymap.set("n", "<leader>qc", ":cclose<CR>")


-- Obsidian keymaps
vim.keymap.set("n", "<leader>o", "Obsidian<CR>")
wk.add({"<leader>o", desc="Obsidian", group="Obsidian"})

-- HTTP requests
wk.add({"<leader>h", group="HTTP"})
wk.add({"<leader>hr", desc="Run HTTP request"})
vim.keymap.set("n", "<leader>hr", ":HttpRequest<CR>")
