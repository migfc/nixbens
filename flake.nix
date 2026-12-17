{
  description = "NixBeans: Configuração declarativa para o Apache NetBeans";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];

      imports = [
        ./nix/lib.nix
        ./nix/packages.nix
        ./nix/checks.nix
      ];

      flake = {
        homeManagerModules = {
          default = import ./modules/home-manager.nix;
          nixbeans = import ./modules/home-manager.nix;
        };
      };
    };
}

