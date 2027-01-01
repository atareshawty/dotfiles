local map = vim.keymap.set

-- render-markdown.nvim: show headings, tables, code blocks and lists with formatting in the buffer.
-- The line under the cursor shows the raw markdown, so you can edit it.
-- It needs the markdown and markdown_inline treesitter parsers.
require("render-markdown").setup({})

-- markdown-preview.nvim: open a live preview in the browser. It shows images and Mermaid diagrams,
-- updates while you type, and scrolls with the cursor.
-- Do not close the preview when you change to a different buffer.
vim.g.mkdp_auto_close = 0

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("MarkdownMappings", { clear = true }),
  pattern = "markdown",
  callback = function(args)
    local opts = { buffer = args.buf, silent = true }
    map("n", "<LocalLeader>mr", "<Cmd>RenderMarkdown buf_toggle<CR>", opts)
    map("n", "<LocalLeader>mp", "<Cmd>MarkdownPreviewToggle<CR>", opts)
  end,
})
