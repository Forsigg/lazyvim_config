local M = {}

M.generate_property_methods = function(line_content)
  -- Поиск pattern self._identifier
  local pattern = "self%._([%w_]+)"
  local attribute_name = string.match(line_content, pattern)

  if not attribute_name then
    return nil, nil
  end

  -- Убираем leading underscore для имени метода (первый символ после _)
  -- Мы знаем, что в атрибуте всегда будет подчеркивание в начале
  local clean_attribute_name = attribute_name
  
  -- Преобразуем имя в формат "Vendor Data" (первое слово с заглавной буквы, разделенные пробелами)
  local human_readable_name = ""
  local parts = {}
  for part in string.gmatch(clean_attribute_name, "[^_]+") do
    table.insert(parts, part)
  end
  
  for i, part in ipairs(parts) do
    if i == 1 then
      -- Первое слово с заглавной буквы
      human_readable_name = human_readable_name .. string.upper(string.sub(part, 1, 1)) .. string.sub(part, 2)
    else
      -- Остальные слова с заглавной буквы
      human_readable_name = human_readable_name .. " " .. string.upper(string.sub(part, 1, 1)) .. string.sub(part, 2)
    end
  end

  -- Генерируем getter метод с docstring
  local getter_method = "    @property\n    def "
    .. clean_attribute_name
    .. "(self) -> Any:\n        \"\"\"" .. human_readable_name .. " getter.\n\n        :return: " .. human_readable_name .. "\n        \"\"\"\n        return self._"
    .. attribute_name
    .. "\n"

   -- Генерируем setter метод с docstring
   local setter_method = "    @"
     .. clean_attribute_name
     .. ".setter\n    def "
     .. clean_attribute_name
     .. "(self, value: Any) -> None:\n        \"\"\"" .. human_readable_name .. " setter.\n\n        :param value: New value for "
     .. human_readable_name
     .. ".\n        \"\"\"\n        self._"
     .. attribute_name
     .. " = value\n"

  return getter_method, setter_method
end

-- Функция для вставки методов в текущую позицию
M.insert_property_methods = function()
  local current_line = vim.api.nvim_get_current_line()
  local getter, setter = M.generate_property_methods(current_line)

  if getter and setter then
    -- Получаем текущую позицию (возвращается 0-индекс, поэтому добавляем 1)
    local current_row = vim.api.nvim_win_get_cursor(0)[1]

    -- Разделяем методы на строки для корректной вставки
    local getter_lines = {}
    local setter_lines = {}

    -- Разбиваем getter на строки
    for line in getter:gmatch("[^\r\n]+") do
      table.insert(getter_lines, line)
    end

    -- Разбиваем setter на строки
    for line in setter:gmatch("[^\r\n]+") do
      table.insert(setter_lines, line)
    end

    -- Добавляем пустую строку перед getter и setter для лучшего форматирования
    table.insert(getter_lines, 1, "")
    table.insert(setter_lines, 1, "")

    -- Объединяем все строки
    local all_lines = {}
    for _, line in ipairs(getter_lines) do
      table.insert(all_lines, line)
    end
    for _, line in ipairs(setter_lines) do
      table.insert(all_lines, line)
    end

    -- Вставляем методы после текущей строки
    vim.api.nvim_buf_set_lines(0, current_row + 1, current_row + 1, false, all_lines)

    -- Перемещаем курсор к началу вставленных методов
    vim.api.nvim_win_set_cursor(0, { current_row + 1, 0 })

    vim.notify("Property методы успешно созданы", vim.log.levels.INFO)
  else
    vim.notify("Не удалось распознать self._identifier в строке", vim.log.levels.WARN)
  end
end

vim.api.nvim_create_user_command("Prop", function()
  M.insert_property_methods()
end, {})


return M
