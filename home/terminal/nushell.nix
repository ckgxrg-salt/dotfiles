{ config, lib, ... }:
let
  cfg = config.terminal.nushell;
in
{
  options.terminal.nushell = {
    enable = lib.mkEnableOption "ckgxrg's nushell configurations";
    settings = lib.mkOption {
      type = lib.types.lines;
      description = "Nushell configuration in Nu format";
      default = "";
    };
  };

  config = lib.mkIf cfg.enable {
    home.shell.enableNushellIntegration = true;
    home.shellAliases = {
      rm = "rm -i";
    };

    programs.nushell = {
      enable = cfg.enable;
      loadSessionVariables = true;
      configFile.text = ''
        $env.MANPAGER = "nvim +Man!";

        $env.config = {
          show_banner: false
          error_style: "fancy"
          table: {
            mode: reinforced
            index_mode: auto
          }
          completions: {
            case_sensitive: false
            algorithm: "fuzzy"
          }
          filesize: {
            unit: metric
          }
        }
      ''
      + cfg.settings;
    };
  };
}
