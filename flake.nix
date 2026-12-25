{
  description = "ckgxrg's NixOS Configuration";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    ckgpkgs = {
      url = "git+https://codeberg.org/ckgxrg/ckgpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/nur";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    {
      nixpkgs,
      nur,
      ckgpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      ckgs = ckgpkgs.packages.${system};
      deployScript = pkgs.writeShellScriptBin "deploy" ''
        action="''${1:-switch}"
        if [ "$#" -gt 0 ]; then
          shift
        fi
        exec nh os "$action" . --ask "$@"
      '';
    in
    {
      nixosConfigurations = {
        Rhyslow = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit ckgs;
          };
          modules = [
            {
              nixpkgs.overlays = ckgpkgs.overlays.${system}.all ++ [
                (import ./overlays/patches.nix)
              ];
            }
            ./hosts/rhyslow/os.nix
            ./os
            nur.modules.nixos.default
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.ckgxrg.imports = [
                ./hosts/rhyslow/home.nix
                ./home
              ];
              home-manager.extraSpecialArgs = {
                inherit ckgs;
              };
            }
          ];
        };

        Daywatch = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit ckgs;
          };
          modules = [
            {
              nixpkgs.overlays = ckgpkgs.overlays.${system}.all ++ [
                (import ./overlays/patches.nix)
              ];
            }
            ./hosts/daywatch/os.nix
            ./os
            nur.modules.nixos.default
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.ckgxrg.imports = [
                ./hosts/daywatch/home.nix
                ./home
              ];
              home-manager.extraSpecialArgs = {
                inherit ckgs;
              };
            }
          ];
        };
      };

      devShells.${system}.default = pkgs.mkShellNoCC {
        name = "dotfiles";

        buildInputs = with pkgs; [
          stylua
          deployScript
        ];
      };
    };
}
