{
  osConfig,
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.program.fcitx5;

  rime = pkgs.fcitx5-rime.override {
    rimeDataPkgs = with pkgs; [
      rime-ice
      rime-data
      rime-zhwiki
      rime-moegirl
    ];
  };
in
{
  options.program.fcitx5 = {
    enable = lib.mkEnableOption "Enable Fcitx5 input method";
  };

  config = lib.mkIf cfg.enable {
    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5 = {
        waylandFrontend = true;
        addons = [
          rime
          pkgs.fcitx5-mozc-ut
        ];
        settings = {
          inputMethod = {
            GroupOrder."0" = "Default";
            "Groups/0" = {
              Name = "Default";
              "Default Layout" = "us";
              DefaultIM = "rime";
            };
            "Groups/0/Items/0".Name = "keyboard-us";
            "Groups/0/Items/1".Name = "rime";
            "Groups/0/Items/2".Name = "mozc";
          };

          globalOptions = {
            Hotkey = {
              AltTriggerKeys = "";
            };
            "Hotkey/TriggerKeys"."0" = "Control+space";
          };

          addons = {
            clipboard.globalSection = {
              # Disable
              TriggerKey = "";
            };
            classicui.globalSection = {
              Font = "${osConfig.theme.fonts.name} ${toString osConfig.theme.fonts.sizes.popups}";
              MenuFont = "${osConfig.theme.fonts.name} ${toString osConfig.theme.fonts.sizes.popups}";
              TrayFont = "${osConfig.theme.fonts.name} ${toString osConfig.theme.fonts.sizes.popups}";
            };
          };
        };
      };
    };

    # Rime configurations
    xdg.dataFile."fcitx5/rime" = {
      source = ./rime;
      recursive = true;
    };

    # Marker file for refreshing build cache
    # This is required since nix builds the files on unix timestamp 1,
    # which is deemed "unchanged" in librime, thus not refreshing the configuration automatically.
    xdg.dataFile."fcitx5/rime/.nix-hash" = {
      text = ''
        ${./rime}
        ${rime.rimeDataDrv}
      '';
      onChange = ''
        (
          build=${lib.escapeShellArg "${config.xdg.dataHome}/fcitx5/rime/build"}
          if [[ -d "$build" && ! -L "$build" ]]; then
            rm -f -- "$build"/*.yaml
          fi
        )
      '';
    };
  };
}
