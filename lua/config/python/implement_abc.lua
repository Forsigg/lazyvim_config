-- ImplementABC command for Neovim
-- This command generates an implementation of an ABC class by class name

local M = {}

local function strip(value)
  return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function get_first_base_class(bases)
  local first_base = bases:match("^%s*([^,]+)")
  if not first_base then
    return nil
  end

  first_base = strip(first_base):match("^([%w_%.]+)")
  if not first_base then
    return nil
  end

  return first_base:match("([%w_]+)$")
end

local function find_class_end(buf, class_line, class_indent)
  local line_count = vim.api.nvim_buf_line_count(buf)
  for i = class_line + 1, line_count - 1 do
    local line = vim.api.nvim_buf_get_lines(buf, i, i + 1, false)[1]
    if line and line:match("%S") then
      local indent = line:match("^(%s*)")
      if #indent <= #class_indent then
        return i
      end
    end
  end

  return line_count
end

local function generated_class_to_methods(output, class_indent)
  local lines = vim.split(output, "\n", { plain = true })
  if lines[#lines] == "" then
    table.remove(lines)
  end

  if lines[1] and lines[1]:match("^class%s+") then
    table.remove(lines, 1)
  end

  while lines[1] == "" do
    table.remove(lines, 1)
  end

  local reindented = {}
  for _, line in ipairs(lines) do
    if line:sub(1, 4) == "    " then
      table.insert(reindented, class_indent .. line)
    elseif line == "" then
      table.insert(reindented, line)
    else
      table.insert(reindented, class_indent .. "    " .. line)
    end
  end

  return reindented
end

local function collect_existing_methods(buf, class_start, class_end, class_indent)
  local methods = {}
  for i = class_start + 1, class_end - 1 do
    local line = vim.api.nvim_buf_get_lines(buf, i, i + 1, false)[1]
    if line then
      local indent, method_name = line:match("^(%s*)async%s+def%s+([%w_]+)%s*%(")
      if not method_name then
        indent, method_name = line:match("^(%s*)def%s+([%w_]+)%s*%(")
      end

      if method_name and #indent > #class_indent then
        methods[method_name] = true
      end
    end
  end

  return methods
end

local function split_generated_methods(method_lines, class_indent)
  local methods = {}
  local current_method
  local method_indent = vim.pesc(class_indent .. "    ")

  for _, line in ipairs(method_lines) do
    local method_name = line:match("^" .. method_indent .. "async%s+def%s+([%w_]+)%s*%(")
      or line:match("^" .. method_indent .. "def%s+([%w_]+)%s*%(")

    if method_name then
      current_method = { name = method_name, lines = {} }
      table.insert(methods, current_method)
    end

    if current_method then
      table.insert(current_method.lines, line)
    end
  end

  return methods
end

local function flatten_methods(methods)
  local lines = {}
  for _, method in ipairs(methods) do
    for _, line in ipairs(method.lines) do
      table.insert(lines, line)
    end
  end

  return lines
end

function M.implement_abc(class_name)
  if not class_name or class_name == "" then
    vim.notify("Error: Please provide a class name (e.g., :ImplementABC CWEDAO)", vim.log.levels.ERROR)
    return
  end

  -- Execute the Python script with class name argument
  local cmd =
    string.format("python3 %s %s", vim.fn.expand("~//.config/nvim/lua/config/python/implement_abc.py"), class_name)

  local handle = io.popen(cmd)
  if handle then
    local result = handle:read("*a")
    handle:close()

    if result and #result > 0 then
      -- Append result to current buffer
      local lines = vim.split(result, "\n")
      local buf = vim.api.nvim_get_current_buf()
      local current_line_count = vim.api.nvim_buf_line_count(buf)

      -- Insert at the end of the buffer
      vim.api.nvim_buf_set_lines(buf, current_line_count, current_line_count, false, lines)

      vim.notify("ABC Implementation generated successfully", vim.log.levels.INFO)
    else
      vim.notify("Error: No implementation generated - check if class exists", vim.log.levels.ERROR)
    end
  else
    vim.notify("Error: Could not execute Python script", vim.log.levels.ERROR)
  end
end

function M.implement_abc_under_cursor()
  local buf = vim.api.nvim_get_current_buf()
  local cursor_line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local line = vim.api.nvim_buf_get_lines(buf, cursor_line, cursor_line + 1, false)[1]
  local class_name = vim.fn.expand("<cword>")

  if not line or class_name == "" then
    vim.notify("Could not determine class under cursor", vim.log.levels.WARN)
    return
  end

  local class_indent, declared_class_name, bases = line:match("^(%s*)class%s+([%w_]+)%s*%((.-)%)%s*:")
  if declared_class_name ~= class_name then
    vim.notify("Place cursor on a class name with a base class", vim.log.levels.WARN)
    return
  end

  local base_class = get_first_base_class(bases)
  if not base_class then
    vim.notify("Could not determine base class for " .. class_name, vim.log.levels.WARN)
    return
  end

  local script_path = vim.fn.expand("~/.config/nvim/lua/config/python/implement_abc.py")
  local output = vim.fn.system({ "python3", script_path, base_class })
  if vim.v.shell_error ~= 0 then
    vim.notify(strip(output), vim.log.levels.ERROR)
    return
  end

  local method_lines = generated_class_to_methods(output, class_indent)
  if #method_lines == 0 then
    vim.notify("No implementation generated for " .. base_class, vim.log.levels.ERROR)
    return
  end

  local class_end = find_class_end(buf, cursor_line, class_indent)
  local existing_methods = collect_existing_methods(buf, cursor_line, class_end, class_indent)
  local missing_methods = {}
  for _, method in ipairs(split_generated_methods(method_lines, class_indent)) do
    if not existing_methods[method.name] then
      table.insert(missing_methods, method)
    end
  end

  if #missing_methods == 0 then
    vim.notify("All " .. base_class .. " methods are already implemented in " .. class_name, vim.log.levels.INFO)
    return
  end

  method_lines = flatten_methods(missing_methods)

  for i = cursor_line + 1, class_end - 1 do
    local body_line = vim.api.nvim_buf_get_lines(buf, i, i + 1, false)[1]
    if body_line and body_line:match("^%s*pass%s*$") then
      vim.api.nvim_buf_set_lines(buf, i, i + 1, false, method_lines)
      vim.notify("Implemented " .. base_class .. " methods in " .. class_name, vim.log.levels.INFO)
      return
    end
  end

  vim.api.nvim_buf_set_lines(buf, class_end, class_end, false, method_lines)
  vim.notify("Implemented " .. base_class .. " methods in " .. class_name, vim.log.levels.INFO)
end

-- Register the command with argument support
vim.api.nvim_create_user_command("ImplementABC", function(opts)
  M.implement_abc(opts.fargs[1])
end, { nargs = "?", complete = "customlist,ABCClassComplete" })

return M
