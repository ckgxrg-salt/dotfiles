{ ckgs, pkgs, ... }:
{
  device = {
    hostname = "Rhyslow";
    hostCPU = "amd";
    hostGPU = "amd";
    wifi = true;
    bt = true;
    version = "25.11";
  };
  boot = {
    kernelPackages = pkgs.linuxPackages_xanmod_latest;
    splash = "spin";
  };
  # hardware = {
  #   nvidia = {
  #     powerManagement = {
  #       enable = true;
  #       finegrained = true;
  #     };
  #     prime = {
  #       nvidiaBusId = "PCI:1@0:0:0";
  #       amdgpuBusId = "PCI:12@0:0:0";
  #       offload = {
  #         enable = true;
  #         enableOffloadCmd = true;
  #       };
  #     };
  #   };
  # };
  login = {
    u2f.enable = true;
  };
  program = {
    fwupd.enable = true;
    gamemode.enable = true;
    mihomo.enable = true;
    nix.enable = true;
    netbird.enable = true;
    openrgb.enable = true;
    steam.enable = true;
    sunshine.enable = true;
    wivrn.enable = true;
  };
  theme = {
    cursor = {
      name = "KrisCursor";
      size = 32;
    };
    fonts.sizes = {
      applications = 16;
      desktop = 24;
      popups = 14;
      terminal = 14;
    };
    icons = {
      package = pkgs.vimix-icon-theme;
      name = "Vimix-amethyst-dark";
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
    ./overrides/mark-gpu.nix
  ];
}
