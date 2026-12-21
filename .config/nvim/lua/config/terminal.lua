-- Alacritty 0.13 reports Enter/Backspace/Tab/Esc twice when Neovim enables the kitty keyboard
-- protocol, so pop the pushed flags whenever Neovim may have (re)enabled them.
local function disable_kitty_keyboard()
  io.stdout:write("\27[<9u")
  io.stdout:flush()
end

local group = vim.api.nvim_create_augroup("DisableKittyKeyboard", { clear = true })

vim.api.nvim_create_autocmd({ "UIEnter", "VimResume", "FocusGained", "TermResponse" }, {
  group = group,
  callback = function()
    vim.defer_fn(disable_kitty_keyboard, 50)
  end,
})
