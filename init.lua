-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

vim.opt.colorcolumn = "80"
vim.opt.scrolloff = 10

vim.keymap.set("n", "J", ":lua vim.diagnostic.open_float()<CR>", { noremap = true, silent = true })

vim.keymap.set("n", "<C-v>", ":vs<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "P", "<cmd>pu<CR>")

vim.keymap.set("n", "<C-n>", "<cmd>Neotree<CR>")

vim.keymap.set("n", "tn", function()
  require("neotest").run.run()
end, { desc = "Run the nearest test" })
vim.keymap.set("n", "tf", function()
  require("neotest").run.run(vim.fn.expand("%"))
end, { desc = "Run the test file" })

vim.keymap.set("n", "gb", ":Gitsigns blame_line<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "gh", ":Gitsigns preview_hunk<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "go", function()
  local file_path = vim.fn.expand("%:p")
  local line_num = vim.fn.line(".")

  if file_path == "" then
    vim.notify("No file in current buffer", vim.log.levels.ERROR)
    return
  end

  local blame_cmd =
    string.format("git blame -L %d,%d --porcelain %s 2>/dev/null", line_num, line_num, vim.fn.shellescape(file_path))
  local blame_handle = io.popen(blame_cmd)
  if not blame_handle then
    vim.notify("Failed to run git blame", vim.log.levels.ERROR)
    return
  end

  local blame_output = blame_handle:read("*a")
  blame_handle:close()

  if blame_output == "" then
    vim.notify("Not in a git repository or file not tracked", vim.log.levels.ERROR)
    return
  end

  local commit = blame_output:match("^([a-f0-9]+)")
  if not commit or commit:match("^0+$") then
    vim.notify("Line not yet committed", vim.log.levels.ERROR)
    return
  end

  local remote_handle = io.popen("git config --get remote.origin.url 2>/dev/null")
  if not remote_handle then
    vim.notify("Failed to get remote URL", vim.log.levels.ERROR)
    return
  end

  local remote_url = remote_handle:read("*a"):gsub("%s+", "")
  remote_handle:close()

  if remote_url == "" then
    vim.notify("No remote origin found", vim.log.levels.ERROR)
    return
  end

  local github_url = remote_url:gsub("git@github%.com:", "https://github.com/"):gsub("%.git$", "")
  local commit_url = github_url .. "/commit/" .. commit

  os.execute("open " .. vim.fn.shellescape(commit_url))
  vim.notify("Opening commit in browser: " .. commit:sub(1, 7))
end, { desc = "Open commit for current line in GitHub" })

vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })
