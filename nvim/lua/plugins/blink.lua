-- Completion with blink.cmp: https://cmp.saghen.dev
-- Use the default keymaps and sources. LSP capabilities are set by blink.cmp itself.
require("blink.cmp").setup({
  keymap = { preset = "default" },
  completion = {
    -- Show the documentation of the selected item next to the menu.
    documentation = { auto_show = true },
  },
  -- Show the parameters of the function under the cursor while you type the arguments.
  signature = { enabled = true },
})
