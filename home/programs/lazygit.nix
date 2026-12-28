{
  config,
  lib,
  ...
}:
let
  cfg = config.program.lazygit;
in
{
  options.program.lazygit = {
    enable = lib.mkEnableOption "Enable lazygit";
  };

  config = lib.mkIf cfg.enable {
    programs.lazygit = {
      enable = true;
      shellWrapperName = "lg";
      settings = {
        gui = {
          tabWidth = 2;
          border = "single";
        };
        git = {
          overrideGpg = true;
        };
        update = {
          method = "never";
        };
      };
    };
  };
}
