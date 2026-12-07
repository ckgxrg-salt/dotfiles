require("which-key").setup({
  preset = "modern",
  spec = {
    { "<leader>b", group = "Buffers", icon = " " },
    { "<leader>c", group = "Code", icon = " " },
    { "<leader>l", group = "LSP", icon = " " },
    { "<leader>n", group = "Document", icon = "󰠮 " },
    { "<leader>t", group = "Search / Lists", icon = "󰭎 " },
    { "<leader>d", group = "Debug", icon = " ", mode = { "n", "v" } },
    { "<leader>r", group = "Run / Test", icon = "󰙨 " },
  },
})
vim.keymap.set({ "n", "v", "i" }, "<F1>", ":WhichKey<CR>", { desc = "Keymaps" })
