vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>eu", "<Cmd>Undotree<CR>", { desc = "Undo Tree" })
