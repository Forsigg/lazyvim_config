-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Disable autoformat on save
vim.g.autoformat = false

-- Line numbers
function LineNumberColors()
    vim.api.nvim_set_hl(0, 'CursorLineNr', { fg='white', bold=true })
    vim.api.nvim_set_hl(0, 'LineNrAbove', { fg='white', bold=false })
    vim.api.nvim_set_hl(0, 'LineNr', { fg='#ffe5b4', bold=true })
    vim.api.nvim_set_hl(0, 'LineNrBelow', { fg='white', bold=false })
end
LineNumberColors()

-- Virtcolumn config
vim.g.virtcolumn_char = " |"
vim.g.virtcolumn_priority = 10

-- Disable animations
vim.g.snacks_animate = false

-- Vim-doge config
vim.g.doge_doc_standard_python = "reST"
