{
  description = "NixBeans: Configuração declarativa para o Apache NetBeans";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, git-hooks-nix, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      imports = [
        git-hooks-nix.flakeModule
        ./nix/lib.nix
        ./nix/packages.nix
        ./nix/checks.nix
        ./nix/devshell.nix
      ];

      flake = {
        homeManagerModules = {
          default = import ./modules/home-manager.nix;
          nixbeans = import ./modules/home-manager.nix;
        };
      };
    };
}
