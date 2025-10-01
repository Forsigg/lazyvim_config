return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    event_handlers = {
      {
        event = "file_open_registered",
        handler = function (file_path)
          vim.cmd("Neotree close")
        end
      }
    }
  },
}
