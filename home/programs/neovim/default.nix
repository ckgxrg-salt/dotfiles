{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
{
  options.program.neovim = {
    enable = lib.mkEnableOption "Enable default Neovim settings";
  };

  config = lib.mkIf config.program.neovim.enable {
    theme.matugen.templates.nvim = {
      input_path = ../../theme/templates/nvim.lua;
      output_path = "${config.xdg.configHome}/nvim/lua/matugen.lua";
      post_hook = "pkill -USR1 nvim";
    };

    programs.neovim = {
      enable = true;
      defaultEditor = true;
      withRuby = false;
      withPython3 = false;

      # List all plugins here
      plugins = with pkgs.vimPlugins; [
        # Utilities
        nvim-web-devicons
        telescope-nvim
        flash-nvim
        nvim-nio
        nui-nvim

        # Completion
        blink-cmp

        # Debug
        nvim-dap
        nvim-dap-view
        nvim-dap-virtual-text

        # Test
        neotest

        # Interface
        oil-nvim
        oil-git-nvim
        fidget-nvim
        edgy-nvim
        alpha-nvim
        bufferline-nvim
        lualine-nvim
        vim-illuminate
        tiny-inline-diagnostic-nvim

        # Widgets
        hlchunk-nvim
        inc-rename-nvim
        aerial-nvim
        actions-preview-nvim
        nvim-lightbulb

        # Decorations
        base16-nvim
        tiny-glimmer-nvim
        neoscroll-nvim
        smear-cursor-nvim

        # Session
        auto-session
        project-nvim

        # Misc
        im-select-nvim
        todo-comments-nvim
        lsp_signature-nvim
        mini-bufremove
        mini-surround
        nvim-autopairs
        gitsigns-nvim
        guess-indent-nvim

        # Help & Support
        which-key-nvim

        # Language-specific
        nvim-lspconfig
        nvim-jdtls
        render-markdown-nvim
        csvview-nvim
        rustaceanvim
        vimtex

        # Codestyle
        conform-nvim
        nvim-lint
        (nvim-treesitter.withPlugins (
          grammars: with grammars; [
            markdown
            markdown_inline
            latex
            html
            nix
            json
            toml
            yaml
            typst
            rust
            java
            sql
            typescript
            cpp
            python
          ]
        ))
      ];

      # LSP servers, formatters and linters that are not specific to projects
      extraPackages = with pkgs; [
        marksman
        nixd
        nixfmt
        deadnix

        # for dap
        fd
        # for actions-preview
        delta
      ];

      initLua = ''
        vim.g.hostname = "${osConfig.networking.hostName}"
      ''
      + lib.fileContents ./init.lua;
    };

    xdg.configFile = {
      "nvim/lua/plugins" = {
        source = ./plugins;
        recursive = true;
      };
      "nvim/after/ftplugin" = {
        source = ./ftplugin;
        recursive = true;
      };
    };
  };
}
