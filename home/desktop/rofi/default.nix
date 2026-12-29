{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.desktop.rofi;
in
{
  options.desktop.rofi.enable = lib.mkEnableOption "Rofi";

  config = lib.mkIf cfg.enable {
    theme.matugen.templates.rofi = {
      input_path = ../../theme/templates/rofi-colors.rasi;
      output_path = "${config.xdg.configHome}/rofi/colors.rasi";
    };

    programs.rofi = {
      enable = true;
      package = pkgs.rofi.override {
        rofi-unwrapped = pkgs.rofi-unwrapped.override { x11Support = false; };
      };
      theme = ./theme.rasi;
      settings = {
        font = "${osConfig.theme.fonts.name} ${toString osConfig.theme.fonts.sizes.popups}";
        dpi = 96;
        terminal = "kitty";
        show-icons = true;
        icon-theme = osConfig.theme.icons.name;
        matching = "fuzzy";
        display-drun = "";
        drun-display-format = "{name}[&#10;<span size='small' alpha='60%'>{generic}</span>]";
      };
    };
  };
}
