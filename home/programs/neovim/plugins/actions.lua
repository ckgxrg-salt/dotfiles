vim.cmd.packadd("cfilter")

local diagnostics_title = "Live Diagnostics"

vim.api.nvim_create_autocmd("DiagnosticChanged", {
  desc = "Update diagnostics quickfix list",
  callback = function()
    vim.diagnostic.setqflist({ title = diagnostics_title, open = false })
  end,
})

vim.keymap.set("n", "<leader>cd", function()
  vim.diagnostic.setqflist({ title = diagnostics_title, open = true })
end, { desc = "Diagnostics" })

local function open_quickfix(list)
  vim.fn.setqflist({}, " ", list)
  vim.cmd.copen()
end

vim.keymap.set("n", "<leader>cf", function()
  vim.lsp.buf.definition({ on_list = open_quickfix })
end, { desc = "Definitions" })
vim.keymap.set("n", "<leader>ce", function()
  vim.lsp.buf.references(nil, { on_list = open_quickfix })
end, { desc = "References" })
vim.keymap.set("n", "<leader>ci", function()
  vim.lsp.buf.implementation({ on_list = open_quickfix })
end, { desc = "Implementations" })

require("inc_rename").setup()
vim.keymap.set("n", "<leader>cr", ":IncRename ", { desc = "Rename" })

require("aerial").setup({
  backends = { "lsp", "treesitter", "markdown" },
  highlight_on_hover = true,
})
vim.keymap.set("n", "<leader>to", ":AerialToggle<CR>", { desc = "Outline" })

require("actions-preview").setup({
  highlight_command = {
    require("actions-preview.highlight").delta(),
  },
  backend = { "telescope" },
})
vim.keymap.set("n", "<leader>ca", require("actions-preview").code_actions, { desc = "Code Actions" })

require("nvim-lightbulb").setup({
  autocmd = { enabled = true },
  sign = {
    text = "",
  },
})

vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>tu", "<Cmd>Undotree<CR>", { desc = "Undo Tree" })

vim.keymap.set("n", "gd", "<C-]>", { desc = "Go to Definition" })
vim.keymap.set("n", "<C-LeftMouse>", "<LeftMouse><C-]>", { desc = "Go to Definition" })
