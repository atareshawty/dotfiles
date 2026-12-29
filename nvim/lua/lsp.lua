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

-- TypeScript and JavaScript
vim.lsp.enable('vtsls')
-- ESLint starts only in a project that has an ESLint config file (eslint.config.js,
-- .eslintrc.*, or "eslintConfig" in package.json). The lspconfig root_dir does this check.
vim.lsp.enable('eslint')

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

-- Find the Prettier that the project installs in node_modules.
-- Return nil when the project does not use Prettier.
local function get_prettier_cmd(bufnr)
  local filename = vim.api.nvim_buf_get_name(bufnr)
  for dir in vim.fs.parents(filename) do
    local bin = vim.fs.joinpath(dir, "node_modules", ".bin", "prettier")
    if vim.fn.executable(bin) == 1 then
      return { bin, "--stdin-filepath", filename }, dir
    end
  end
  return nil
end

-- Format the buffer with Prettier. Do not change the buffer if Prettier fails.
-- Prettier uses the project config, and gives back ignored files with no change.
local function prettier_format(bufnr)
  local cmd, root = get_prettier_cmd(bufnr)
  if not cmd then
    return
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local input = table.concat(lines, "\n") .. "\n"
  local res = vim.system(cmd, { text = true, stdin = input, cwd = root }):wait(5000)

  if res.code ~= 0 or not res.stdout then
    vim.notify("prettier: " .. (res.stderr or "failed"), vim.log.levels.WARN)
    return
  end
  if res.stdout == input then
    return
  end

  local formatted = vim.split(res.stdout, "\n", { plain = true })
  if formatted[#formatted] == "" then
    table.remove(formatted)
  end
  -- Keep the cursor and scroll position, because set_lines replaces all lines.
  vim.api.nvim_buf_call(bufnr, function()
    local view = vim.fn.winsaveview()
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, formatted)
    vim.fn.winrestview(view)
  end)
end

-- Fix TypeScript and JavaScript files on save using ESLint, then format them using Prettier
-- ESLint attaches only in projects that use ESLint, and Prettier runs only in projects
-- that install it, so other projects are not changed.
-- LspEslintFixAll is a buffer command from the lspconfig eslint config. It is synchronous,
-- so the fixes are in the buffer before Prettier runs and Neovim writes the file.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("JavaScriptAutoFix", { clear = true }),
  pattern = { "*.js", "*.jsx", "*.mjs", "*.cjs", "*.ts", "*.tsx", "*.mts", "*.cts" },
  callback = function(args)
    if #vim.lsp.get_clients({ bufnr = args.buf, name = "eslint" }) > 0 then
      vim.api.nvim_buf_call(args.buf, function()
        vim.cmd("LspEslintFixAll")
      end)
    end
    prettier_format(args.buf)
  end,
})

-- The lspconfig eslint config sets experimental.useFlatConfig when it finds a flat config file.
-- With that setting, the server asks for the FlatESLint class, which ESLint 10 removed,
-- so the server reports no problems. ESLint 9 and later use flat config by default,
-- so remove the setting for them. Keep it for ESLint 8, which needs it.
local lspconfig_eslint_before_init = vim.lsp.config.eslint.before_init
vim.lsp.config('eslint', {
  before_init = function(params, config)
    if lspconfig_eslint_before_init then
      lspconfig_eslint_before_init(params, config)
    end
    local root = config.root_dir
    local package_json = root and vim.fs.joinpath(root, "node_modules", "eslint", "package.json")
    local ok, package = pcall(function()
      return vim.json.decode(table.concat(vim.fn.readfile(package_json), "\n"))
    end)
    local major = ok and tonumber((package.version or ""):match("^(%d+)"))
    if major and major >= 9 and config.settings.experimental then
      config.settings.experimental.useFlatConfig = nil
    end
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
