-- Use NERDTree to open directories, not the Neovim 0.13 built-in directory browser.
-- When both handle the same BufEnter, NERDTree deletes the directory buffer first, and the
-- built-in browser then fails with "Invalid buffer id". Set this before plugins load.
vim.g.loaded_nvim_dir_plugin = 1

require("plugins")

require("auto-commands")
require("colors")
require("file-mappings")
require("folding")
require("keymaps")
require("lsp")
require("options")

require("plugins.aerial")
require("plugins.blink")
require("plugins.fzf")
require("plugins.markdown")
require("plugins.neoterm")
require("plugins.nerdtree")
require("plugins.tagbar")
require("plugins.treesitter")
require("plugins.vim-test")
require("plugins.word-motion")
