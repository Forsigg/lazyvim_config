vim.api.nvim_create_user_command("LocalPackage", function(args)
  local package_name = args.fargs[1]
  local bufnr = vim.api.nvim_get_current_buf()

  if package_name == nil then
    vim.notify("You must pass one argument - name for local package")
    return
  end

  -- Find and replace package in dependencies block
  local dep_line_number = vim.fn.search(package_name .. "==")
  if dep_line_number <= 0 then
    vim.notify("Package with name " .. package_name .. " not found in dependencies.")
    return
  end

  local package_name_with_underscores = string.gsub(package_name, "-", "_")
  
  vim.api.nvim_buf_set_lines(
    bufnr,
    dep_line_number - 1,
    dep_line_number,
    false,
    {
      "#" .. vim.api.nvim_buf_get_lines(bufnr, dep_line_number -1, dep_line_number, false)[1],
      '    "' .. package_name .. " @ file:///home/aberkhmiller/code/" .. package_name .. "/dist/" .. package_name_with_underscores .. "-0.1-py3-none-any.whl" .. '",'
    }
  )

  -- Find and replace package in sources block
  local index_dep_line = vim.fn.search(package_name .. " = { index")
  if index_dep_line <= 0 then
    vim.notify("Package with name " .. package_name .. " not found in sources indexes.")
    return
  end
  
  vim.api.nvim_buf_set_lines(
    bufnr,
    index_dep_line - 1,
    index_dep_line,
    false,
    { "# " .. vim.api.nvim_buf_get_lines(bufnr, index_dep_line -1, index_dep_line, false)[1] }
  )

  -- Add direct references directive if it not set
  local direct_references_line = vim.fn.search("allow-direct-references = true")
  if direct_references_line <= 0 then
    local line_count = vim.api.nvim_buf_line_count(bufnr)
    vim.api.nvim_buf_set_lines(
      bufnr,
      line_count,
      line_count,
      false,
      {
        "",
        "[tool.hatch.metadata]",
        "allow-direct-references = true"
      }
    )
  end

end, { nargs = 1 })
