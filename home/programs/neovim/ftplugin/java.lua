vim.keymap.set("n", "<leader>lm", require("jdtls").organize_imports, { desc = "Java: Organise imports", buffer = true })
vim.keymap.set("n", "<leader>lv", require("jdtls").extract_variable, { desc = "Java: Extract variable", buffer = true })
vim.keymap.set("n", "<leader>lc", require("jdtls").extract_constant, { desc = "Java: Extract constant", buffer = true })
