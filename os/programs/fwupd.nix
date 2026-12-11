{ config, lib, ... }:
let
  cfg = config.program.fwupd;
in
{
  options.program.fwupd = {
    enable = lib.mkEnableOption "Enable fwupd service";
  };

  config = lib.mkIf cfg.enable {
    services.fwupd = {
      enable = true;
    };
  };
}
