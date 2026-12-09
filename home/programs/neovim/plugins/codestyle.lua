require("conform").setup({
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = function(bufnr)
    -- Disable with a global or buffer-local variable
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end
    return { timeout_ms = 500, lsp_format = "fallback" }
  end,
  formatters = {
    -- Force 2 spaces with stylua
    stylua = {
      prepend_args = { "--indent-type", "Spaces", "--indent-width", "2" },
    },
  },
  formatters_by_ft = {
    _ = { "squeeze_blanks", "trim_whitespace", "trim_newlines" },
    c = { "clang-format" },
    cpp = { "clang-format" },
    java = { "google-java-format" },
    rust = { "rustfmt" },
    nix = { "nixfmt" },
    sql = { "sqruff" },
    tex = { "latexindent" },
    typst = { "typstyle" },
    lua = { "stylua" },
    css = { "prettier" },
    scss = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    python = { "ruff_format" },
  },
  notify_no_formatters = true,
})
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

vim.api.nvim_create_user_command("FormatDisable", function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = "Disable autoformat-on-save",
  bang = true,
})
vim.api.nvim_create_user_command("FormatEnable", function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = "Re-enable autoformat-on-save",
})

require("lint").linters_by_ft = {
  c = { "clangtidy" },
  cpp = { "clangtidy" },
  java = { "checkstyle" },
  rust = { "clippy" },
  nix = { "deadnix" },
  sql = { "sqruff" },
  tex = { "lacheck" },
  css = { "eslint" },
  scss = { "eslint" },
  typescript = { "eslint" },
  typescriptreact = { "eslint" },
  python = { "ruff" },
}
require("lint").linters.checkstyle.config_file = "/google_checks.xml"
vim.api.nvim_create_autocmd({ "BufWritePost" }, {
  callback = function()
    require("lint").try_lint()
  end,
})

vim.opt.foldlevelstart = 99
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
