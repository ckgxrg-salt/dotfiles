vim.lsp.inlay_hint.enable(true)

vim.lsp.enable("clangd")
vim.lsp.enable("ts_ls")
vim.lsp.enable("sqruff")
vim.lsp.enable("qmlls")

vim.lsp.config("nixd", {
  settings = {
    nixd = {
      options = {
        nixos = {
          expr = "(builtins.getFlake (toString ./.)).nixosConfigurations." .. vim.g.hostname .. ".options",
        },
        home_manager = {
          expr = "(builtins.getFlake (toString ./.)).nixosConfigurations."
            .. vim.g.hostname
            .. ".options.home-manager.users.type.getSubOptions []",
        },
      },
    },
  },
})
vim.lsp.enable("nixd")

vim.g.rustaceanvim = {
  server = {
    default_settings = {
      ["rust-analyzer"] = {
        inlayHints = {
          lifetimeElisionHints = { enable = "always" },
        },
      },
    },
    standalone = false,
  },
}

vim.lsp.config["jdtls"] = {
  settings = {
    java = {
      codeGeneration = {
        generateComments = true,
        toString = {
          template = "${object.className}{${member.name()}=${member.value},${otherMembers}}",
        },
        useBlocks = true,
      },
    },
  },
}
vim.lsp.enable("jdtls")

vim.lsp.enable("marksman")
require("render-markdown").setup({
  completions = {
    blink = { enabled = true },
  },
})

require("csvview").setup()

vim.lsp.enable("texlab")
vim.g.vimtex_view_general_viewer = "okular"
vim.g.vimtex_view_general_options = "--unique file:@pdf#src:@line@tex"
vim.g.vimtex_compiler_method = "latexmk"
vim.g.vimtex_compiler_latexmk_engines = {
  ["_"] = "-xelatex",
  ["pdfdvi"] = "-pdfdvi",
  ["pdfps"] = "-pdfps",
  ["pdflatex"] = "-pdf",
  ["luatex"] = "-lualatex",
  ["lualatex"] = "-lualatex",
  ["xelatex"] = "-xelatex",
  ["context (pdftex)"] = "-pdf -pdflatex=texexec",
  ["context (luatex)"] = "-pdf -pdflatex=context",
  ["context (xetex)"] = "-pdf -pdflatex='texexec --xtx'",
}

vim.lsp.config["tinymist"] = {
  settings = {
    exportPdf = "onType",
    semanticTokens = "disable",
  },
}
vim.lsp.enable("tinymist")
vim.api.nvim_create_user_command("TinymistOpenPdf", function()
  local filepath = vim.api.nvim_buf_get_name(0)

  if filepath:match("%.typ$") then
    local pdf_path = filepath:gsub("%.typ$", ".pdf")

    vim.system({ "okular", pdf_path })
  end
end, {})

vim.lsp.enable("pylsp")
