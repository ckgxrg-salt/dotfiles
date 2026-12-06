-- Options
vim.opt.breakindent = true
vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = { "menuone", "noselect", "noinsert" }
vim.opt.laststatus = 3
vim.opt.linebreak = true
vim.opt.mouse = "a"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.splitkeep = "screen"
vim.opt.splitright = true
vim.opt.termguicolors = true
vim.opt.undofile = true
vim.opt.winborder = "single"
vim.opt.wrap = true

vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2

vim.opt.list = true
vim.opt.listchars = {
  space = "·",
  tab = "▸·",
  trail = "·",
  nbsp = "␣",
}

-- Globals
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Diagnostics
vim.diagnostic.config({
  signs = true,
  underline = true,
  update_in_insert = true,
})

-- Keybinds
vim.keymap.set("n", "<A-j>", "gj")
vim.keymap.set("n", "<A-k>", "gk")
vim.keymap.set("n", "<A-Down>", "gj")
vim.keymap.set("n", "<A-Up>", "gk")

local function update_theme()
  local matugen_path = os.getenv("XDG_CONFIG_HOME") .. "/nvim/lua/matugen.lua"
  local file, err = io.open(matugen_path, "r")
  if err ~= nil then
    vim.print("Cannot load matugen theme")
  else
    dofile(matugen_path)
    io.close(file)
  end
  dofile(os.getenv("XDG_CONFIG_HOME") .. "/nvim/lua/plugins/interface.lua")
end

vim.api.nvim_create_autocmd("Signal", {
  pattern = "SIGUSR1",
  callback = update_theme,
})

update_theme()

-- Imports
require("plugins.debug")
require("plugins.langs")
require("plugins.utils")
require("plugins.codestyle")
require("plugins.completions")
require("plugins.interface")
require("plugins.actions")
require("plugins.editor")
require("plugins.decorations")
require("plugins.misc")
require("plugins.session")
require("plugins.test")
require("plugins.support")
