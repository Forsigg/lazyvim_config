local function response_buffer(output, is_json)
  vim.cmd("botright new")

  local buffer = vim.api.nvim_get_current_buf()
  vim.bo[buffer].buftype = "nofile"
  vim.bo[buffer].bufhidden = "wipe"
  vim.bo[buffer].swapfile = false
  vim.bo[buffer].filetype = is_json and "json" or ""
  vim.api.nvim_buf_set_lines(buffer, 0, -1, false, vim.split(output, "\n", { plain = true }))
  vim.bo[buffer].modifiable = false
end

local function format_json(output, callback)
  if output == "" or vim.fn.executable("jq") == 0 then
    callback(output, false)
    return
  end

  vim.system({ "jq", "." }, { text = true, stdin = output }, function(result)
    callback(result.code == 0 and result.stdout or output, result.code == 0)
  end)
end

local function parse_request(lines)
  local variables = {}
  local request_start = 1
  for index, line in ipairs(lines) do
    local name, value = line:match("^@([%a_][%w_]*)%s*=%s*(.-)%s*$")
    if name then
      variables[name] = value
      request_start = index + 1
    elseif line ~= "" then
      request_start = index
      break
    end
  end

  local request_lines = vim.list_slice(lines, request_start)
  local missing_variable
  for index, line in ipairs(request_lines) do
    request_lines[index] = line:gsub("{{([%a_][%w_]*)}}", function(name)
      local value = variables[name]
      if value == nil then
        missing_variable = name
        return "{{" .. name .. "}}"
      end
      return value
    end)
  end
  if missing_variable then
    return nil, "Undefined variable: " .. missing_variable
  end

  local method, url
  if request_lines[1] then
    method, url = request_lines[1]:match("^(%S+)%s+(%S+)%s*$")
  end
  if not method or not url then
    return nil, "The first line must contain METHOD and URL"
  end

  local headers = {}
  local body_start
  for index = 2, #request_lines do
    local line = request_lines[index]
    if line == "" then
      body_start = index + 1
      break
    end
    if not line:match("^[^:]+:%s*.*$") then
      return nil, "Invalid header on line " .. index
    end
    headers[#headers + 1] = line
  end

  local body = body_start and table.concat(vim.list_slice(request_lines, body_start), "\n") or nil
  return { method = method, url = url, headers = headers, body = body }
end

vim.api.nvim_create_user_command("HttpRequest", function()
  if vim.fn.expand("%:e") ~= "http" then
    vim.notify("HttpRequest works only in .http buffers", vim.log.levels.ERROR)
    return
  end

  local request, error_message = parse_request(vim.api.nvim_buf_get_lines(0, 0, -1, false))
  if not request then
    vim.notify(error_message, vim.log.levels.ERROR)
    return
  end

  local args = { "http", "--ignore-stdin" }
  if request.body and request.body ~= "" then
    vim.list_extend(args, { "--raw", request.body })
  end
  vim.list_extend(args, { request.method, request.url })
  vim.list_extend(args, request.headers)

  vim.system(args, { text = true }, function(result)
    format_json(result.stdout, function(formatted_output, is_json)
      vim.schedule(function()
        local output = formatted_output
        if result.stderr ~= "" then
          output = output .. (output ~= "" and "\n" or "") .. result.stderr
        end
        if result.code ~= 0 then
          output = output .. "\nHTTPie exited with code " .. result.code
        end
        response_buffer(output, is_json)
      end)
    end)
  end)
end, { desc = "Run request from the current .http buffer" })
