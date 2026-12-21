{
  config,
  lib,
  ckgs,
  ...
}:
let
  cfg = config.desktop.dwsh;
in
{
  options.desktop.dwsh = {
    enable = lib.mkEnableOption "Enable dwsh";
    package = lib.mkPackageOption ckgs "dwsh" { };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    systemd.user = {
      services = {
        "dwsh" = {
          Unit = {
            Description = "Daywatch Desktop Shell";
            PartOf = [ "graphical-session.target" ];
          };
          Service = {
            Type = "exec";
            ExecStart = "${cfg.package}/bin/dwsh";
            Restart = "on-failure";
            Environment = "FORTUNE_DIR=${config.home.homeDirectory}/.local/share/fortune";
          };
          Install = {
            WantedBy = [ "graphical-session.target" ];
          };
        };
      };
    };
  };
}
