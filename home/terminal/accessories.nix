{ config, lib, ... }:
let
  cfg = config.terminal.accessories;
in
{
  options.terminal.accessories = {
    enable = lib.mkEnableOption "Enable default terminal accessories";
  };

  config = lib.mkIf cfg.enable {
    programs.pay-respects = {
      enable = true;
      options = [
        "--alias"
        "f"
      ];
    };

    programs.atuin = {
      enable = true;
      flags = [ "--disable-up-arrow" ];
    };

    programs.carapace = {
      enable = true;
    };
  };
}
