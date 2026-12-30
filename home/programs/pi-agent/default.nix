{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.program.pi-agent;
in
{
  options.program.pi-agent = {
    enable = lib.mkEnableOption "Enable Pi coding agent";
  };

  config = lib.mkIf cfg.enable {
    programs.pi-coding-agent = {
      enable = true;
      configDir = "${config.xdg.configHome}/pi";
      mutableSettings = true;
      appendSystem = ''
        Use Pi's native `read` tool to view standalone images and screenshots.
        Reserve `document_screenshot` for rendering document pages.

        The user's interactive shell is Nushell.
        Use Nushell syntax for commands intended for the user to run,
        and Bash syntax for Pi's `bash` tool.
      '';
      extraPackages = with pkgs; [
        nodejs
        pandoc
      ];
      settings = {
        tuiMode = "fullscreen";
        theme = "dark";
        steeringMode = "all";
        followUpMode = "all";
        terminal.showTerminalProgress = true;
        # Use handoff manually
        compaction.enabled = false;
        packages = [
          "npm:pi-web-access"
          "npm:pi-markdown-preview"
          "npm:pi-docparser"
          "npm:pi-ask-user"
          "npm:pi-open-tui"
        ];
      };
    };

    # Example extension shipped with pi, but not used by default
    xdg.configFile = {
      "pi/extensions/handoff.ts".source = ./handoff.ts;

      "pi/web-search.json".text = builtins.toJSON {
        ssrf.allowRanges = [ "198.18.0.0/15" ];
      };
    };
  };
}
