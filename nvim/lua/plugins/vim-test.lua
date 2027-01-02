local map = vim.keymap.set
local opts = { silent = true }

-- vim-test reads its settings from variables with a "#" in the name, for example
-- g:test#strategy. In Lua, use vim.g["test#strategy"], not vim.g.test_strategy.

-- Run tests in the neoterm split.
vim.g["test#strategy"] = "neoterm"
vim.g["test#python#pytest#options"] = "-q"

-- Project root: the nearest folder above the current file that has a project file.
-- vim-test looks for runner config (pyproject.toml, uv.lock, package.json) only in
-- Neovim's working folder. In a nested project, for example server/pyproject.toml,
-- it then does not find pytest. vim-test goes to this folder before it makes the command.
local root_markers = {
  "pyproject.toml", "pytest.ini", "setup.cfg", "tox.ini",
  "package.json", "Gemfile", "go.mod", "Cargo.toml",
}
vim.g["test#project_root"] = function()
  return vim.fs.root(0, root_markers) or vim.fn.getcwd()
end

-- The command uses paths from the project root, but the neoterm shell is in
-- a different folder. Thus, go to the project root in a subshell before the command
-- runs, so the shell folder does not change. Clear the screen first.
-- :TestLast gives the last command again from the current file, which can be in
-- a different project. Thus, keep the root of the last run for \rl.
local last_root = nil
local running_last = false

local function root_transform(cmd)
  local root = running_last and last_root or vim.fn.getcwd()
  last_root = root
  return "clear; (cd " .. vim.fn.shellescape(root) .. " && " .. cmd .. ")"
end

vim.g["test#custom_transformations"] = { root = root_transform }
vim.g["test#transformation"] = "root"

local function test_last()
  running_last = true
  local ok, err = pcall(vim.cmd, "TestLast")
  running_last = false
  if not ok then
    vim.notify(err, vim.log.levels.ERROR)
  end
end

map("n", "<LocalLeader>rb", ":wa | :TestFile<CR>", opts)
map("n", "<LocalLeader>rf", ":wa | :TestNearest<CR>", opts)
map("n", "<LocalLeader>rl", function()
  vim.cmd("wa")
  test_last()
end, opts)
