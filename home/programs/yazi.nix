{ config, lib, ... }:
let
  cfg = config.program.yazi;
in
{
  options.program.yazi.enable = lib.mkEnableOption "Yazi terminal file manager";

  config = lib.mkIf cfg.enable {
    programs.yazi = {
      enable = true;
      shellWrapperName = "yy";
      settings = {
        mgr.show_symlink = true;
        preview.wrap = "yes";
      };
      keymap = {
        mgr.prepend_keymap = [
          {
            on = "<C-p>";
            run = "shell 'kitty --detach --session project.conf --directory .'";
            desc = "Open 3 terminals in a row";
          }
        ];
      };
    };
  };
}
