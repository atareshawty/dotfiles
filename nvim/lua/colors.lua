vim.cmd("syntax on")

-- GitHub theme, light or dark from the 'background' option.
-- At startup, Neovim asks the terminal for its background color and sets 'background'.
-- When the OS changes between light and dark mode, Ghostty tells Neovim, and Neovim
-- updates 'background'. The OptionSet autocmd then loads the correct colorscheme.
-- Ghostty uses the same pair of themes (see ghostty/config.ghostty).
local themes = {
  light = { colorscheme = "github_light_default", airline = "onehalflight" },
  dark = { colorscheme = "github_dark_default", airline = "onehalfdark" },
}

local function apply_theme()
  local theme = themes[vim.o.background] or themes.dark
  if vim.g.colors_name ~= theme.colorscheme then
    vim.cmd.colorscheme(theme.colorscheme)
  end
  vim.g.airline_theme = theme.airline
  -- AirlineTheme is available only after vim-airline loads.
  if vim.fn.exists(":AirlineTheme") == 2 then
    vim.cmd.AirlineTheme(theme.airline)
  end
end

vim.api.nvim_create_autocmd("OptionSet", {
  group = vim.api.nvim_create_augroup("BackgroundTheme", { clear = true }),
  pattern = "background",
  callback = apply_theme,
})

apply_theme()
