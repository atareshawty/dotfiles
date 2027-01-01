local autocmd = vim.api.nvim_create_autocmd

-- Names to hide in the tree. Each item is a regex for the file or directory name.
-- "[[dir]]" at the end matches only directories. Push "f" in the tree to show them again.
vim.g.NERDTreeIgnore = { "^__pycache__$[[dir]]" }

-- Exit Nvim if NERDTree is the only window remaining
autocmd("BufEnter", {
  pattern = "*",
  callback = function()
    if vim.fn.winnr("$") == 1
      and vim.b.NERDTreeType == "primary" then
      vim.cmd("q")
    end
  end,
})
