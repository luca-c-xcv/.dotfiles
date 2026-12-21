-- Imports the parts of ~/.vimrc that make sense in Neovim; the file itself is never modified.
local M = {}

local VIMRC = vim.fn.expand("~/.vimrc")

-- Settings imported from the SETTINGS section; plugin, theme and font options are skipped.
local ALLOWED_OPTIONS = {
  number = true, cursorline = true, hlsearch = true, showmatch = true,
  wildmenu = true, showcmd = true, clipboard = true, mouse = true,
  tabstop = true, shiftwidth = true, softtabstop = true, expandtab = true,
  autoindent = true, termguicolors = true,
}

-- Vim treats a trailing `" comment` on a mapping line as part of the mapping, so strip it.
local function strip_comment(line)
  if line:match("^%s*let%s") then
    return line
  end
  return (line:gsub("%s+\".*$", ""))
end

local function run(line)
  local ok, err = pcall(vim.cmd, line)
  if not ok then
    vim.notify("vimrc import failed: " .. line .. "\n" .. err, vim.log.levels.WARN)
  end
end

local function mapping_section(lines)
  local out, inside = {}, false
  for _, line in ipairs(lines) do
    if not inside and line:match('^"%s*MAPPING') then
      inside = true
    elseif inside and line:match('^"%s*}}}') then
      break
    elseif inside and not line:match('^%s*"') and line:match("%S") then
      table.insert(out, strip_comment(line))
    end
  end
  return out
end

local function allowed_settings(lines)
  local out = {}
  for _, line in ipairs(lines) do
    local name = line:match("^set%s+(%a+)")
    if name and ALLOWED_OPTIONS[name] then
      table.insert(out, strip_comment(line))
    end
  end
  return out
end

-- Plugin-specific mappings from the vimrc, replaced by their Neovim counterparts.
local function plugin_overrides()
  local map = vim.keymap.set
  map({ "n", "v", "o" }, "<C-e>", "<cmd>Neotree toggle<CR>", { desc = "Toggle explorer" })
  map("n", "<F8>", "<cmd>AerialToggle!<CR>", { desc = "Toggle outline sidebar" })
  map("n", "<leader>o", "<cmd>Telescope aerial<CR>", { desc = "Outline finder" })
  map("n", "<leader>O", "<cmd>AerialOpen<CR>", { desc = "Open outline sidebar" })
  -- Free <C-w> for the built-in window commands; tab close moves to <leader>tc.
  pcall(vim.keymap.del, "n", "<C-w>")
  map("n", "<leader>tc", "<cmd>tabclose<CR>", { desc = "Close tab" })
end

function M.setup()
  if vim.fn.filereadable(VIMRC) == 0 then
    return
  end
  local lines = vim.fn.readfile(VIMRC)
  for _, line in ipairs(allowed_settings(lines)) do
    run(line)
  end
  for _, line in ipairs(mapping_section(lines)) do
    run(line)
  end
  plugin_overrides()
end

return M
