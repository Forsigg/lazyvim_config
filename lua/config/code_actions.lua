local none_ls = require("null-ls")

none_ls.register({
  name = "Python code actions",
  method = none_ls.methods.CODE_ACTION,
  filetypes = { "python" },
  generator = {
    fn = function(params)
      local actions = {}

      -- Generate docstring
      table.insert(actions, {
        title = "Generate docstring",
        action = function()
          vim.cmd(":DogeGenerate reST")
        end,
      })

      -- Format function
      table.insert(actions, {
        title = "Format function definition to multiline",
        action = function()
          -- Получаем текущую строку
          local line_num = vim.api.nvim_win_get_cursor(0)[1] - 1
          local line = vim.api.nvim_buf_get_lines(0, line_num, line_num + 1, false)[1]

          -- Проверяем, что это определение функции (с учетом async)
          if not line:match("^%s*async%s+def ") and not line:match("^%s*def ") then
            vim.notify("Not a function definition line")
            return
          end

          -- Извлекаем части функции с помощью паттернов
          local indent = line:match("^(%s*)")
          local is_async = line:match("^%s*async%s+def ") ~= nil
          local func_name

          if is_async then
            func_name = line:match("async%s+def%s+(%S+)%s*%(")
          else
            func_name = line:match("def%s+(%S+)%s*%(")
          end

          local params = line:match("%((.-)%)%s*%-?%>?%s*([%w%[%]%s%,%:_%.%']*):?$")
          local return_type = line:match("%)%s*%-?%>?%s*([%w%[%]%s%,%:_%.%']*):?$")

          if not func_name or not params then
            vim.notify("Could not parse function definition")
            return
          end

          -- Убираем двоеточие из возвращаемого типа если оно есть
          if return_type then
            return_type = return_type:gsub(":%s*$", "")
          end

          -- Разбиваем параметры по запятым
          local param_list = {}
          for param in params:gmatch("[^,]+") do
            table.insert(param_list, param:match("^%s*(.-)%s*$"))
          end

          -- Собираем новое форматирование
          local new_lines = {}
          if is_async then
            table.insert(new_lines, indent .. "async def " .. func_name .. "(")
          else
            table.insert(new_lines, indent .. "def " .. func_name .. "(")
          end

          -- Добавляем параметры с отступами
          for i, param in ipairs(param_list) do
            if i == #param_list then
              table.insert(new_lines, indent .. "    " .. param)
            else
              table.insert(new_lines, indent .. "    " .. param .. ",")
            end
          end

          -- Закрывающая скобка и возвращаемый тип
          if return_type and return_type ~= "" then
            table.insert(new_lines, indent .. ") -> " .. return_type .. ":")
          else
            table.insert(new_lines, indent .. "):")
          end

          -- Заменяем строку
          vim.api.nvim_buf_set_lines(0, line_num, line_num + 1, false, new_lines)
        end,
      })

      -- Aider my custom code action
      table.insert(actions, {
        title = "[Aider] Ask AI generate docstring in reST style",
        action = function()
          vim.cmd("normal! O# Add docstring, AI!")
        end,
      })

      table.insert(actions, {
        title = "[Aider] Ask AI explain function",
        action = function()
          vim.cmd("normal! O# Explain this function, AI?")
        end,
      })

      table.insert(actions, {
        title = "[Aider] Ask AI generate for function",
        action = function()
          vim.cmd(
            "normal! O# Создай тест для этой функции. Ты должен следовать тому, как тесты сейчас написаны в директории tests, пиши в таком же стиле. Не забудь пометки # Arrange # Act и # Assert, AI!"
          )
        end,
      })

      return actions
    end,
  },
})
