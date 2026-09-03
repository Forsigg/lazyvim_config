local settings = require("config.settings")

local M = {}
local quickfix_context

local function encode(value)
  return vim.uri_encode(value):gsub("/", "%%2F")
end

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "GitLab" })
end

local function git_output(args)
  local result = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
  if result.code ~= 0 then
    return nil, result.stderr
  end
  return vim.trim(result.stdout)
end

local function current_project()
  local remote, remote_error = git_output({ "remote", "get-url", "origin" })
  if not remote then
    return nil, "Cannot determine Git remote: " .. remote_error
  end

  local project = remote:match("^[^@]+@[^:]+:(.+)%.git$")
    or remote:match("ssh://[^/]+/(.+)%.git$")
    or remote:match("https?://[^/]+/(.+)%.git$")
  if not project then
    return nil, "Unsupported Git remote URL: " .. remote
  end
  return project
end

local function current_branch()
  local branch, branch_error = git_output({ "branch", "--show-current" })
  if not branch or branch == "" then
    return nil, "Cannot determine current branch: " .. (branch_error or "detached HEAD")
  end
  return branch
end

local function request(path, callback)
  local url = settings.GITLAB_URL:gsub("/$", "") .. "/api/v4" .. path
  vim.system({
    "curl",
    "--fail-with-body",
    "--silent",
    "--show-error",
    "--header",
    "PRIVATE-TOKEN: " .. settings.GITLAB_TOKEN,
    url,
  }, { text = true }, function(result)
    vim.schedule(function()
      if result.code ~= 0 then
        callback(nil, vim.trim(result.stderr ~= "" and result.stderr or result.stdout))
        return
      end

      local ok, response = pcall(vim.json.decode, result.stdout)
      if not ok then
        callback(nil, "Invalid GitLab API response: " .. response)
        return
      end
      callback(response)
    end)
  end)
end

function M.merge_request_for_branch(callback)
  local project, project_error = current_project()
  local branch, branch_error = current_branch()
  if not project or not branch then
    callback(nil, project_error or branch_error)
    return
  end

  local path = "/projects/" .. encode(project) .. "/merge_requests?state=opened&source_branch=" .. encode(branch)
  request(path, function(merge_requests, request_error)
    if not merge_requests then
      callback(nil, request_error)
      return
    end
    callback(merge_requests[1])
  end)
end

function M.comments_for_merge_request(project, merge_request, only_unresolved, callback)
  local comments = {}
  local page = 1
  local path = "/projects/" .. encode(project) .. "/merge_requests/" .. merge_request.iid .. "/discussions?per_page=100"

  local function fetch_page()
    request(path .. "&page=" .. page, function(discussions, request_error)
      if not discussions then
        callback(nil, request_error)
        return
      end

      for _, discussion in ipairs(discussions) do
        for _, note in ipairs(discussion.notes) do
          if not note.system and (not only_unresolved or not note.resolved) then
            table.insert(comments, { discussion_id = discussion.id, note = note })
          end
        end
      end

      if #discussions == 100 then
        page = page + 1
        fetch_page()
        return
      end
      callback(comments)
    end)
  end

  fetch_page()
end

local function quickfix_items(comments)
  local items = {}
  local discussion_id
  local thread = 0
  for _, comment in ipairs(comments) do
    local note = comment.note
    local position = note.position or {}
    local filename = position.new_path or position.old_path
    local line = position.new_line or position.old_line
    local author = note.author and note.author.username or "unknown"
    local text = (note.body or ""):gsub("\n", " ")

    if comment.discussion_id ~= discussion_id then
      discussion_id = comment.discussion_id
      thread = thread + 1
      local location = filename and string.format(" (%s:%s)", filename, line or 1) or ""
      table.insert(items, { text = string.format("Thread %d%s", thread, location), valid = 0 })
    end

    table.insert(items, {
      filename = filename,
      lnum = line,
      text = string.format("  %s: %s", author, text),
      type = note.resolved and "I" or "W",
    })
  end
  return items
end

function M.open_comments_quickfix(only_unresolved)
  local project, project_error = current_project()
  if not project then
    notify(project_error, vim.log.levels.ERROR)
    return
  end

  M.merge_request_for_branch(function(merge_request, merge_request_error)
    if merge_request_error then
      notify(merge_request_error, vim.log.levels.ERROR)
      return
    end
    if not merge_request then
      notify("No open merge request for the current branch", vim.log.levels.WARN)
      return
    end

    quickfix_context = { project = project, merge_request = merge_request, only_unresolved = only_unresolved ~= false }
    M.refresh_comments_quickfix()
  end)
end

function M.open_merge_request()
  M.merge_request_for_branch(function(merge_request, merge_request_error)
    if merge_request_error then
      notify(merge_request_error, vim.log.levels.ERROR)
      return
    end
    if not merge_request then
      notify("No open merge request for the current branch", vim.log.levels.WARN)
      return
    end

    vim.ui.open(merge_request.web_url)
  end)
end

function M.refresh_comments_quickfix()
  if not quickfix_context then
    M.open_comments_quickfix()
    return
  end

  local context = quickfix_context
  M.comments_for_merge_request(
    context.project,
    context.merge_request,
    context.only_unresolved,
    function(comments, comments_error)
      if not comments then
        notify(comments_error, vim.log.levels.ERROR)
        return
      end

      vim.fn.setqflist({}, " ", {
        title = string.format(
          "GitLab MR !%s %s comments (r: refresh)",
          context.merge_request.iid,
          context.only_unresolved and "unresolved" or "all"
        ),
        items = quickfix_items(comments),
        context = context,
      })
      vim.cmd("copen")
      local winid = vim.fn.getqflist({ winid = 0 }).winid
      if winid ~= 0 then
        vim.keymap.set(
          "n",
          "r",
          M.refresh_comments_quickfix,
          { buffer = vim.api.nvim_win_get_buf(winid), desc = "Refresh GitLab comments" }
        )
      end
    end
  )
end

vim.api.nvim_create_user_command("GitLabComments", function(options)
  M.open_comments_quickfix(options.args ~= "false")
end, {
  nargs = "?",
  complete = function()
    return { "false" }
  end,
  desc = "Open GitLab MR comments in quickfix",
})
vim.api.nvim_create_user_command("GitLabOpenMR", M.open_merge_request, { desc = "Open current branch GitLab MR" })
vim.api.nvim_create_user_command(
  "GitLabCommentsRefresh",
  M.refresh_comments_quickfix,
  { desc = "Refresh GitLab MR comments quickfix" }
)

return M
