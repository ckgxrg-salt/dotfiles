{ ckgs, pkgs, ... }:
{
  device = {
    hostname = "Daywatch";
    laptop = true;
    hostCPU = "intel";
    hostGPU = "intel";
    wifi = true;
    bt = true;
    version = "25.11";
  };
  boot = {
    kernelPackages = pkgs.linuxPackages_zen;
    splash = "loader_2";
  };
  login = {
    u2f.enable = true;
  };
  virtualisation.waydroid.enable = true;
  program = {
    fwupd.enable = true;
    gamemode.enable = true;
    mihomo.enable = true;
    nix.enable = true;
    steam.enable = true;
    netbird.enable = true;
    tuned.enable = true;
    thermald.enable = true;
  };
  theme = {
    cursor = {
      name = "KrisCursor";
      size = 32;
    };
    fonts.sizes = {
      applications = 24;
      desktop = 24;
      popups = 20;
      terminal = 20;
    };
    icons = {
      package = pkgs.vimix-icon-theme;
      name = "Vimix-black-dark";
    };
  };
  fonts = {
    packages = with pkgs; [
      ckgs.metropolitan-line
      lxgw-wenkai
      googlesans-code

      # Symbols
      twitter-color-emoji
      fira-math
      nerd-fonts.iosevka

      # Fallback fonts
      noto-fonts
      noto-fonts-cjk-sans
    ];
    fontconfig.defaultFonts = {
      sansSerif = [
        "MetropolitanLine"
        "LXGW WenKai"
      ];
      serif = [
        "MetropolitanLine"
        "LXGW WenKai"
      ];
      monospace = [
        "GoogleSansCode"
        "LXGW WenKai Mono"
      ];
      emoji = [ "Twitter Color Emoji" ];
    };
  };

  imports = [
    ./overrides/boot.nix
    ./overrides/fstab.nix
    ./overrides/touchscreen.nix
  ];
}
