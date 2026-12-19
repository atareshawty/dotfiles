-- All available language servers can be found here:
-- https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
-- NOTE: You need to have the language server installed on your system for it to work.
local map = vim.keymap.set

-- Python
vim.lsp.enable('ruff')
vim.lsp.enable('ty')

-- Terraform (Hashicorp Official LS, not the community one)
vim.lsp.enable('terraformls')

-- Beancount
vim.lsp.enable('beancount')

-- Show diagnostics in a floating window on cursor hold
vim.api.nvim_create_augroup("lsp_diagnostics_auto", { clear = true })
vim.api.nvim_create_autocmd({ "CursorHold" }, {
  group = "lsp_diagnostics_auto",
  callback = function()
    vim.diagnostic.open_float(nil, { scope = "cursor" })
  end,
})

-- Adjust the 'updatetime' for responsiveness
-- Default is 4000ms (4 seconds)
vim.opt.updatetime = 300

---------------------
-- GENERAL KEYMAPS --
---------------------
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local opts = { buffer = ev.buf, silent = true }

    map("n", "K", function()
      if vim.tbl_contains({ "vim", "help" }, vim.bo.filetype) then
        vim.cmd("h " .. vim.fn.expand("<cword>"))
      else
        vim.lsp.buf.hover()
      end
    end, opts)

    map("n", "gd", vim.lsp.buf.definition, opts)
    map("n", "gy", vim.lsp.buf.type_definition, opts)
    map("n", "gi", vim.lsp.buf.implementation, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
  end,
})

--------------------------
-- LSP specific configs --
--------------------------
-- Autoformat beancount files on save

local function get_autobean_cmd(bufnr)
  local root = vim.fs.root(bufnr, { "pyproject.toml", "uv.lock", ".git" }) or vim.fn.getcwd()

  -- 1. Check local .venv first (zero uv startup overhead)
  local venv_bin = root .. "/.venv/bin/autobean-format"
  if vim.fn.executable(venv_bin) == 1 then
    return { venv_bin, "-" }, root
  end

  -- 2. Check global PATH (e.g. `uv tool install autobean-format`)
  if vim.fn.executable("autobean-format") == 1 then
    return { "autobean-format", "-" }, root
  end

  -- 3. Fallback to `uv run` if inside a uv project
  if vim.fn.executable("uv") == 1 and vim.fn.filereadable(root .. "/pyproject.toml") == 1 then
    return { "uv", "run", "autobean-format", "-" }, root
  end

  return nil, root
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("BeancountSmartFormat", { clear = true }),
  pattern = { "*.bean", "*.beancount" },
  callback = function(args)
    local cmd, root = get_autobean_cmd(args.buf)

    if cmd then
      local lines = vim.api.nvim_buf_get_lines(args.buf, 0, -1, false)
      local input = table.concat(lines, "\n") .. "\n"

      local res = vim.system(cmd, { text = true, stdin = input, cwd = root }):wait()

      if res.code == 0 and res.stdout then
        local formatted = vim.split(res.stdout, "\n", { plain = true })
        if formatted[#formatted] == "" then
          table.remove(formatted)
        end
        vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, formatted)
        return
      end
    end

    -- Fallback to beancount-language-server's native formatter
    vim.lsp.buf.format({
      bufnr = args.buf,
      async = false,
    })
  end,
})

-- Autoformat Python files on save using Ruff LSP
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("PythonAutoFormat", { clear = true }),
    pattern = "*.py",
    callback = function()
        -- Apply all auto-fixable diagnostics
        vim.lsp.buf.code_action({
            context = {
                only = { "source.fixAll.ruff" },
            },
            apply = true,
        })
        -- Run the standard LSP formatting request (Ruff LSP provides this capability)
        vim.lsp.buf.format({ async = false })
    end,
})

-- Autoformat Terraform files on save using Terraform LSP
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("TerraformAutoFormat", { clear = true }),
    pattern = "*.tf",
    callback = function()
        -- Apply all auto-fixable diagnostics
        vim.lsp.buf.code_action({
            context = {
                only = { "source.fixAll.terraformls" },
            },
            apply = true,
        })
        -- Run the standard LSP formatting request (Ruff LSP provides this capability)
        vim.lsp.buf.format({ async = false })
    end,
})

vim.lsp.config('ty', {
  settings = {
    ty = {
      diagnosticMode = "workspace",

      -- turn off inlay hints similar to your Pyright settings
      inlayHints = {
        variableTypes = "off",
        functionReturnTypes = "off",
        parameterTypes = "off",
      },
    },
  },
})
