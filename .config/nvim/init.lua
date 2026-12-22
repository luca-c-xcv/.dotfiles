vim.g.mapleader = "\\"
vim.g.maplocalleader = ","

require("config.clipboard")
require("config.options")
require("config.terminal")
require("config.vimrc").setup()
require("config.lazy")
