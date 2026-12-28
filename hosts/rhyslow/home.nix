{ pkgs, ckgs, ... }:
{
  program = {
    btop.enable = true;
    cava.enable = true;
    distrobox.enable = true;
    fcitx5.enable = true;
    firefox.enable = true;
    foliate.enable = true;
    fortune.enable = true;
    git.enable = true;
    gpg.enable = true;
    lazygit.enable = true;
    keepassxc.enable = true;
    mangohud.enable = true;
    mpd.enable = true;
    neovim.enable = true;
    yazi.enable = true;
    pi-agent.enable = true;
  };
  home.packages = with pkgs; [
    nvitop
    blockbench
    blender
    iwgtk
    gimp
    libreoffice
    linux-wallpaperengine
    wayvr
    bs-manager
  ];
  daemons = {
    cliphist.enable = true;
    dunst.enable = true;
    udiskie.enable = true;
    polkit-gnome-agent.enable = true;
    hyprlock.enable = true;
    syncthing.enable = true;
  };
  theme = {
    wallpaper = {
      waypaper = {
        enable = true;
        settings = {
          backend = "linux-wallpaperengine";
          linux_wallpaperengine_silent = "True";
        };
      };
    };
  };
  desktop = {
    dwsh = {
      enable = true;
      package = ckgs.dwsh.override {
        scaleFactor = 0.75;
        battery = false;
      };
    };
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
