-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.notify = require("noice").notify

-- Base options
vim.opt.autoread = true

-- Disable autoformat on save
vim.g.autoformat = false
vim.cmd.packadd("nvim.difftool")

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

-- Disable swapfile
vim.opt.swapfile = false

-- Disable animations
vim.g.snacks_animate = false

-- Vim-doge config
vim.g.doge_doc_standard_python = "reST"

-- Python LSP
vim.g.lazyvim_python_lsp = "basedpyright"

vim.diagnostic.handlers["quickfix"] = {
  show = function(_, _, _, _)
    vim.diagnostic.setqflist({ open = false })
  end,
  hide = function(_, _)
    vim.fn.setqflist({}, 'r')
  end
}

vim.g.lazygit_use_custom_config_file_path = 1
vim.g.lazygit_config_file_path = "/home/aberkhmiller/.config/lazygit/config.yml"
