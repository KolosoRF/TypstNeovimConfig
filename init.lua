-- Init core
require("core.theme")
require("core.options")
require("core.keymaps")

-- Init autocmds
local autocmd_dir = vim.fn.stdpath("config") .. "/lua/autocmd"

if vim.fn.isdirectory(autocmd_dir) == 1 then
  for name, type in vim.fs.dir(autocmd_dir) do
    if type == "file" 
      and name:match("%.lua$") 
      and not name:match("^!")
    then
      local module = name:sub(1, -5)
      require("autocmd." .. module)
    end
  end
end

-- Init plugins
local plugin_dir = vim.fn.stdpath("config") .. "/lua/plugins"

if vim.fn.isdirectory(plugin_dir) == 1 then
  for name, type in vim.fs.dir(plugin_dir) do
    if type == "file"
      and name:match("%.lua$")
      and not name:match("^!")
    then
      local module = name:sub(1, -5)
      require("plugins." .. module)
    end
  end
end

-- Init languages
local languages_dir = vim.fn.stdpath("config") .. "/lua/languages"

if vim.fn.isdirectory(languages_dir) == 1 then
  for name, type in vim.fs.dir(languages_dir) do
    if type == "directory" then
      -- Load main language config from languages/<lang>/init.lua
      local lang_init = languages_dir .. "/" .. name .. "/init.lua"
      if vim.fn.filereadable(lang_init) == 1 then
        require("languages." .. name .. ".init")
      end

      -- Load language specific plugins from languages/<lang>/plugins/*.lua
      local lang_plugin_dir = languages_dir .. "/" .. name .. "/plugins"
      if vim.fn.isdirectory(lang_plugin_dir) == 1 then
        for p_name, p_type in vim.fs.dir(lang_plugin_dir) do
          if p_type == "file" and p_name:match("%.lua$") and not p_name:match("^!") then
            local module = p_name:sub(1, -5)
            require("languages." .. name .. ".plugins." .. module)
          end
        end
      end
    end
  end
end

-- Init status-line after mini.icons is loaded
require("core.status-line")

