return {
  "obsidian-nvim/obsidian.nvim",
  version = "*", -- use latest release, remove to use latest commit
  ---@module 'obsidian'
  ---@type obsidian.config
  opts = {
    legacy_commands = false, -- this will be removed in the next major release
    workspaces = {
      {
        name = "notes",
        path = "~/Notes/Notes",
      },
    },
    open_notes_in = "vsplit",
    daily_notes = {
      folder = "Daily",
      date_format = "%d %b %Y (%A)",
      default_tags = { "daily" },
      workdays_only = true,
      template = "date.md"
    },
    templates = {
      enabled = true,
      folder = "Templates",
      date_format = "%Y-%m-D",
      time_format = "%H:%M",
      customizations = {
        date = {
          notes_subdir = "Daily",
          note_id_func = function (title, path)
            return os.date("%d %b %Y (%A)")
          end
        }
      }
    },
  },
}
