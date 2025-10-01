-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local wk = require("which-key")
local gitlab = require("gitlab")

local opts = { silent = true }

-- Jump into buffers
vim.keymap.set("n", "<Tab>", ":BufferLineCycleNext<CR>", opts)
vim.keymap.set("n", "<s-Tab>", ":BufferLineCyclePrev<CR>", opts)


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


-- Gitlab
vim.keymap.del("n", "<leader>gL")

-- Gitlab watch keys
wk.add({"<leader>gL", desc="Gitlab", group="Gitlab"})
wk.add({"<leader>gLM", desc="Choose merge request"})
wk.add({"<leader>gLr", desc="Open review pane"})
wk.add({"<leader>gLs", desc="Open MR summary"})

wk.add({"<leader>gLc", desc="Comments", group="Comments"})
wk.add({"<leader>gLcc", desc="Create comment (one line)"})
wk.add({"<leader>gLcC", desc="Create comment (multi line)"})

wk.add({"<leader>gLd", desc="Move to discussion tree"})
wk.add({"<leader>gLt", desc="Toggle discussion tree"})
wk.add({"<leader>gLo", desc="Open MR in browser"})

wk.add({"<leader>gLn", desc="Create note"})
-------------------------------------------------
-- Gitlab Keymaps
vim.keymap.set("n", "<leader>gLM", gitlab.choose_merge_request)
vim.keymap.set("n", "<leader>gLr", gitlab.review)
vim.keymap.set("n", "<leader>gLs", gitlab.summary)

vim.keymap.set("n", "<leader>gLcc", gitlab.create_comment)
vim.keymap.set("n", "<leader>gLcC", gitlab.create_multiline_comment)

vim.keymap.set("n", "<leader>gLd", gitlab.move_to_discussion_tree_from_diagnostic)
vim.keymap.set("n", "<leader>gLt", gitlab.toggle_discussions)
vim.keymap.set("n", "<leader>gLo", gitlab.open_in_browser)
vim.keymap.set("n", "<leader>gLn", gitlab.create_note)
---------------------------------------------------

-- TODO Comments keymaps
vim.keymap.set("n", "<leader>ft", ":TodoTelescope<CR>")
wk.add({"<leader>ft", desc="Search Todo's"})



-- watch keys for avante
wk.add({"<leader>a", desc="Avante", group="Avante", icon=""})
