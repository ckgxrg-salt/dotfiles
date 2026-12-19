require("tiny-glimmer").setup({
  overwrite = {
    search = { enabled = true },
    undo = { enabled = true },
    redo = { enabled = true },
  },
})

require("neoscroll").setup({
  stop_eof = false,
  hide_cursor = false,
})

require("smear_cursor").setup({
  stiffness = 0.8,
  trailing_stiffness = 0.6,
  stiffness_insert_mode = 0.7,
  trailing_stiffness_insert_mode = 0.7,
  damping = 0.95,
  damping_insert_mode = 0.95,
  distance_stop_animating = 0.5,
})

require("hlchunk").setup({
  chunk = {
    chars = {
      horizontal_line = "─",
      vertical_line = "│",
      left_top = "┌",
      left_bottom = "└",
      right_arrow = "─",
    },
    enable = true,
  },
  indent = { enable = false },
  line_num = { enable = true },
})

require("illuminate").configure({
  providers = { "lsp", "treesitter", "regex" },
  under_cursor = true,
})
