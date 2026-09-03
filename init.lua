-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
require("config.settings")
require("config.commands")
require("config.gitlab")
require("config.http_client")
require("config.python.implement_abc")
require("config.python.add_property")

function EditLineFromLazygit(file_path, line)
  local path = vim.fn.expand("%:p")
  if path == file_path then
    vim.cmd(tostring(line))
  else
    vim.cmd("e " .. file_path)
    vim.cmd(tostring(line))
  end
end

function EditFromLazygit(file_path)
  local path = vim.fn.expand("%:p")
  if path == file_path then
    return
  else
    vim.cmd("e " .. file_path)
  end
end
