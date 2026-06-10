local M = {}

local function scan_recursive(filepath, results, visited)
  filepath = vim.fn.fnamemodify(filepath, ":p")
  if visited[filepath] then return end
  visited[filepath] = true

  if vim.fn.filereadable(filepath) == 0 then return end

  local lines = vim.fn.readfile(filepath)
  local content = table.concat(lines, "\n")

  local parser = vim.treesitter.get_string_parser(content, 'typst')
  if not parser then return end
  local tree = parser:parse()[1]
  local root = tree:root()

  vim.api.nvim_set_hl(0, "TypstOutlineHeading", { link = "Directory" })
  vim.api.nvim_set_hl(0, "TypstOutlineTable", { fg = "#9ac76c" })
  vim.api.nvim_set_hl(0, "TypstOutlineFigure", { fg = "#e0af68" })

  local query = vim.treesitter.query.parse('typst', [[
    (heading) @heading
    (include (string) @path)
    (call
      (ident) @fn_name (#any-of? @fn_name "diss_table" "diss_abb")
    ) @custom_call
  ]])

  local matches = {}
  local seen_nodes = {}

  for _, match, _ in query:iter_matches(root, content, 0, -1) do
    local entry = {}
    for id, node_list in pairs(match) do
      entry[query.captures[id]] = node_list[1]
    end

    local node = entry.heading or entry.custom_call or entry.path
    if node then
      local node_id = node:id()
      if not seen_nodes[node_id] then
        seen_nodes[node_id] = true
        local start_row, start_col = node:range()
        table.insert(matches, { entry = entry, row = start_row, col = start_col })
      end
    end
  end

  table.sort(matches, function(a, b)
    if a.row ~= b.row then return a.row < b.row end
    return a.col < b.col
  end)

  for _, m in ipairs(matches) do
    local cap = m.entry

    if cap.heading then
      local text = vim.treesitter.get_node_text(cap.heading, content)
      local marker_node = cap.heading:child(0)
      local marker = vim.treesitter.get_node_text(marker_node, content)
      local level = #marker

      local display_text = text:gsub("^%=+%s*", ""):gsub("%s*$", "")

      table.insert(results, {
        id = #results + 1,
        type = "heading",
        icon = "",
        icon_hl = "TypstOutlineHeading",
        indent = string.rep("  ", level - 1),
        text = display_text,
        level = level,
        filename = filepath,
        lnum = m.row + 1,
        col = m.col + 1,
      })

    elseif cap.custom_call then
      local fn_name = vim.treesitter.get_node_text(cap.fn_name, content)
      local group = cap.custom_call:child(1)

      local args = {}
      if group and group:type() == "group" then
        for i = 0, group:child_count() - 1 do
          local child = group:child(i)
          if child:type() == "string" then
            local text = vim.treesitter.get_node_text(child, content)
              :gsub('^["\']', '')
              :gsub('["\']$', '')
            table.insert(args, text)
          end
        end
      end

      local caption = args[1] or ""
      local alt = args[2] or ""

      local is_table = (fn_name == "diss_table")

      local text = is_table and (alt ~= "" and alt or caption) or caption

      table.insert(results, {
        id = #results + 1,
        type = is_table and "table" or "figure",
        icon = is_table and "󰓫" or "",
        icon_hl = is_table and "TypstOutlineTable" or "TypstOutlineFigure",
        indent = "    ",
        text = text,
        level = 10,
        filename = filepath,
        lnum = m.row + 1,
        col = m.col + 1,
      })

    elseif cap.path then
      local path = vim.treesitter.get_node_text(cap.path, content)
        :gsub('^["\']', '')
        :gsub('["\']$', '')

      local dir = vim.fn.fnamemodify(filepath, ":h")
      local abs_path = vim.fn.simplify(dir .. "/" .. path)

      scan_recursive(abs_path, results, visited)
    end
  end
end

local collapsed_ids = {}

local function filter_results(all_results)
  local filtered = {}
  local skip_until_level = nil

  for _, res in ipairs(all_results) do
    if skip_until_level then
      if res.level <= skip_until_level then
        skip_until_level = nil
      else
        goto continue
      end
    end

    local display_res = vim.deepcopy(res)

    local has_children = false
    local next_res = all_results[res.id + 1]
    if next_res and next_res.level > res.level then
      has_children = true
    end

    if has_children then
      if collapsed_ids[res.filename .. ":" .. res.lnum] then
        display_res.fold_icon = " "
        skip_until_level = res.level
      else
        display_res.fold_icon = " "
      end
    else
      display_res.fold_icon = "  "
    end

    table.insert(filtered, display_res)
    ::continue::
  end

  return filtered
end

function M.open()
  local typst_utils = require("utils.typst")
  local main_file, _ = typst_utils.get_main_file()
  if not main_file then
    main_file = vim.api.nvim_buf_get_name(0)
    if main_file == "" or not main_file:match("%.typ$") then
      vim.notify("Could not find main file in typst.toml and current file is not a typst file.", vim.log.levels.ERROR)
      return
    end
  end

  local all_results = {}
  scan_recursive(main_file, all_results, {})

  if #all_results == 0 then
    vim.notify("No entries found in " .. main_file, vim.log.levels.INFO)
    return
  end

  local snacks = require("snacks")

  local function get_items()
    local filtered = filter_results(all_results)
    local items = {}

    for _, res in ipairs(filtered) do
      table.insert(items, {
        text = res.text,
        file = res.filename,
        pos = { res.lnum, res.col - 1 },
        res = res,
      })
    end

    return items
  end

  snacks.picker.pick({
    source = "typst_outline",
    items = get_items(),
    prompt = "> ",
    layout = {
      preset = "vertical",
    },

    format = function(item, _)
      local res = item.res
      return {
        { res.fold_icon, "NonText" },
        { res.indent .. res.icon .. " ", res.icon_hl },
        { res.text, "Normal" },
      }
    end,

    preview = "file",

    win = {
      input = {
        keys = {
          ["<Tab>"] = { "toggle_fold", mode = { "n" } },
        },
      },
    },

    actions = {
      toggle_fold = function(picker)
        local item = picker:selected()
        if not item then return end

        local res = item.res
        local key = res.filename .. ":" .. res.lnum

        if collapsed_ids[key] then
          collapsed_ids[key] = nil
        else
          collapsed_ids[key] = true
        end

        picker:set_items(get_items())
      end,
    },

    confirm = function(picker, item)
      picker:close()
      if item then
        vim.cmd("edit " .. vim.fn.fnameescape(item.file))
        vim.api.nvim_win_set_cursor(0, item.pos)
      end
    end,
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function()
    vim.keymap.set("n", "<leader>to", function()
      M.open()
    end, { 
      buffer = true, 
      desc = "Typst Outline", 
      silent = true 
    })
  end,
})

return M
