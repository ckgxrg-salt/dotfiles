require("edgy").setup({
  close_when_all_hidden = false,
  keys = { q = false },
  options = {
    bottom = { size = 0.3 },
    right = { size = 0.5 },
  },
  bottom = {
    { ft = "dap-view", title = "Debug" },
    {
      ft = "qf",
      title = "Quickfix",
      filter = function(_, win)
        local info = vim.fn.getwininfo(win)[1]
        return info ~= nil and info.loclist == 0
      end,
    },
  },
  left = {
    { ft = "nvim-undotree", title = "Undo Tree" },
    { ft = "aerial", title = "Outline" },
    { ft = "neotest-summary", title = "Tests Summary" },
  },
  right = {
    { ft = "help", title = "Help" },
  },
  animate = {
    enabled = false,
  },
})

-- Declare a global function to retrieve the current directory
local detail = false
require("oil").setup({
  default_file_explorer = true,
  watch_for_changes = true,
  columns = {
    "mtime",
    "icon",
  },
  use_default_keymaps = false,
  keymaps = {
    ["<CR>"] = "actions.select",
    ["<C-CR>"] = "actions.open_external",
    ["<C-p>"] = "actions.preview",
    ["<C-l>"] = "actions.refresh",
    ["-"] = { "actions.parent", mode = "n" },
    ["_"] = { "actions.open_cwd", mode = "n" },
    ["q"] = { "actions.close", mode = "n" },
  },
})
vim.keymap.set("n", "-", "<Cmd>Oil --float<CR>", { desc = "Browse Files" })

local bufremove = require("mini.bufremove")

local function close_buffer(buf)
  if not bufremove.delete(buf) then
    return
  end

  local empty = vim.api.nvim_get_current_buf()
  if
    vim.bo[empty].buftype ~= ""
    or vim.bo[empty].modified
    or vim.api.nvim_buf_get_name(empty) ~= ""
    or vim.api.nvim_buf_line_count(empty) ~= 1
    or vim.api.nvim_get_current_line() ~= ""
  then
    return
  end
  for _, other in ipairs(vim.api.nvim_list_bufs()) do
    if other ~= empty and vim.bo[other].buflisted and vim.bo[other].buftype == "" then
      return
    end
  end

  vim.cmd.Alpha()
  if vim.bo.filetype == "alpha" and #vim.fn.win_findbuf(empty) == 0 then
    vim.api.nvim_buf_delete(empty, {})
  end
end

require("bufferline").setup({
  options = {
    close_command = close_buffer,
    right_mouse_command = close_buffer,
    diagnostics = "nvim_lsp",
    diagnostics_indicator = function(_, _, counts)
      local parts = {}
      for _, severity in ipairs({ "error", "warning", "info", "hint" }) do
        local count = counts[severity]
        if count and count > 0 then
          local icon = severity == "error" and "" or (severity == "warning" and "" or "")
          parts[#parts + 1] = count .. icon
        end
      end
      return #parts > 0 and (" " .. table.concat(parts, " ") .. " ") or ""
    end,
    numbers = "ordinal",
    separator_style = "thin",
    custom_filter = function(buf)
      return vim.bo[buf].buftype ~= "quickfix"
    end,
    offsets = {
      { filetype = "aerial", separator = true },
      { filetype = "nvim-undotree", separator = true },
      { filetype = "neotest-summary", separator = true },
      { filetype = "help", separator = true },
    },
  },
})

vim.keymap.set("n", "<C-H>", "<Cmd>BufferLineCyclePrev<CR>", { desc = "Previous Tab" })
vim.keymap.set("n", "<C-L>", "<Cmd>BufferLineCycleNext<CR>", { desc = "Next Tab" })
vim.keymap.set("n", "<C-S-H>", "<Cmd>BufferLineMovePrev<CR>", { desc = "Move Buffer Left" })
vim.keymap.set("n", "<C-S-L>", "<Cmd>BufferLineMoveNext<CR>", { desc = "Move Buffer Right" })
vim.keymap.set("n", "<leader>bb", "<Cmd>Telescope buffers<CR>", { desc = "Find Open Buffer" })
vim.keymap.set("n", "<leader>bd", close_buffer, { desc = "Close Buffer" })
vim.keymap.set("n", "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", { desc = "Toggle Buffer Pin" })
vim.keymap.set("n", "<leader>bj", "<Cmd>BufferLinePick<CR>", { desc = "Pick Buffer by Label" })
vim.keymap.set("n", "<leader>bo", function()
  local current = vim.api.nvim_get_current_buf()
  local is_pinned = require("bufferline.groups")._is_pinned
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local opts = vim.bo[buf]
    if
      buf ~= current
      and opts.buflisted
      and opts.buftype == ""
      and not opts.modified
      and not is_pinned({ id = buf })
    then
      bufremove.delete(buf)
    end
  end
end, { desc = "Close Other Unpinned Buffers" })

require("fidget").setup({
  notification = {
    window = { winblend = 0 },
    override_vim_notify = true,
  },
  progress = {
    display = {
      done_ttl = 5,
      render_limit = 10,
    },
  },
})

require("lualine").setup({
  options = {
    disabled_filetypes = { winbar = { "dap-repl", "dap-view", "dap-view-term" } },
    globalstatus = true,
    theme = "base16",
  },
  sections = {
    lualine_a = {
      "branch",
    },
    lualine_b = {
      {
        "project",
        format = "name",
        no_project = nil,
        separator = " ",
        enclose_pair = nil,
      },
    },
    lualine_x = {
      "filetype",
      "diff",
      "diagnostics",
    },
  },
})

require("alpha").setup({
  layout = {
    { type = "padding", val = 10 },
    {
      opts = { hl = "Type", position = "center" },
      type = "text",
      val = {
        "  ___| | ____ ___  ___ __ __ _           ",
        " / __| |/ / _` \\ \\/ / '__/ _` |          ",
        "| (__|   < (_| |>  <| | | (_| |          ",
        " \\___|_|\\_\\__, /_/\\_\\_|  \\__, | 's Neovim",
        "          |___/          |___/           ",
      },
    },
    { type = "padding", val = 4 },
    {
      opts = { inherit = { position = "center" } },
      type = "group",
      val = {
        {
          on_press = function()
            vim.cmd("ene")
          end,
          opts = { shortcut = "n" },
          type = "button",
          val = "     New file  ",
        },
        {
          on_press = function()
            vim.cmd("Telescope projects")
          end,
          opts = { shortcut = "p" },
          type = "button",
          val = "     Projects  ",
        },
        {
          on_press = function()
            vim.cmd("AutoSession search")
          end,
          opts = { shortcut = "s" },
          type = "button",
          val = "     Sessions  ",
        },
        {
          on_press = function()
            vim.cmd("AutoSession restore")
          end,
          opts = { shortcut = "l" },
          type = "button",
          val = " 󱑀  Last session",
        },
        {
          on_press = function()
            vim.cmd("qa")
          end,
          opts = { shortcut = "q" },
          type = "button",
          val = " 󰜎    Run away  ",
        },
      },
    },
    { type = "padding", val = 4 },
    {
      opts = { hl = "Keyword", position = "center" },
      type = "text",
      val = function()
        return vim.fn.system("fortune")
      end,
    },
  },
})

require("tiny-inline-diagnostic").setup({
  preset = "powerline",
  options = {
    show_source = {
      enabled = true,
    },
    multilines = {
      enabled = true,
    },
    override_open_float = true,
  },
})
