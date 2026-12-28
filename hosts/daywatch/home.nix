{
  config,
  pkgs,
  ...
}:
{
  program = {
    btop.enable = true;
    cava.enable = true;
    fcitx5.enable = true;
    firefox.enable = true;
    foliate.enable = true;
    fortune.enable = true;
    git.enable = true;
    gpg.enable = true;
    lazygit.enable = true;
    neovim.enable = true;
    yazi.enable = true;
    keepassxc.enable = true;
    mpd.enable = true;
    pi-agent.enable = true;
  };
  home.packages = with pkgs; [
    iwgtk
    krita
    rnote
    moonlight-qt
  ];
  daemons = {
    cliphist.enable = true;
    dunst.enable = true;
    udiskie.enable = true;
    wvkbd.enable = true;
    polkit-gnome-agent.enable = true;
    hyprlock.enable = true;
    syncthing.enable = true;
  };
  theme = {
    wallpaper = {
      awww.enable = true;
      waypaper = {
        enable = true;
        settings = {
          folder = "${config.xdg.userDirs.pictures}/Wallpapers";
          backend = "awww";
        };
      };
    };
  };
  desktop = {
    dwsh.enable = true;
    fuzzel.enable = true;
    niri.enable = true;
  };
  terminal = {
    accessories.enable = true;
    bash.enable = true;
    direnv.enable = true;
    kitty.enable = true;
    nushell.enable = true;
    starship.enable = true;
  };

  imports = [
    ./overrides/niri.nix
    ./overrides/fcitx.nix
    ./overrides/scripts.nix
  ];
}
