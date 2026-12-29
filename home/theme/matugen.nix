{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.theme.matugen;
  tomlFormat = pkgs.formats.toml { };
in
{
  options.theme.matugen = {
    templates = lib.mkOption {
      type = tomlFormat.type;
    };
  };

  config = {
    home.packages = with pkgs; [
      matugen
    ];

    xdg.configFile."matugen/config.toml".source = tomlFormat.generate "matugen-config.toml" {
      config = {
        # base0a from tokyo night storm
        fallback_color = "#0db9d7";
        prefer = "darkness";
        contrast = -0.5;
        wallpaper = {
          set = true;
          command = "notify-send 'matugen' 'Generated new colourscheme from {{image}}' --icon color-select-symbolic";
        };
      };
      templates = lib.mapAttrs (_: template: { type = "SchemeExpressive"; } // template) (
        cfg.templates // osConfig.theme.matugen.templates
      );
    };
  };
}
