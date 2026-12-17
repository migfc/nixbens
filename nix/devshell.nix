_:

{
  perSystem = { config, pkgs, ... }: {
    # Faz `nix fmt` formatar o diretório atual (`.`) automaticamente
    formatter = pkgs.writeShellApplication {
      name = "nixfmt-wrapper";
      runtimeInputs = [ pkgs.nixfmt ];
      text = ''
        if [ $# -eq 0 ]; then
          exec nixfmt .
        else
          exec nixfmt "$@"
        fi
      '';
    };

    pre-commit = {
      check.enable = true;

      settings.hooks = {
        nixfmt.enable = true;
        statix.enable = true;
        deadnix.enable = true;
        trim-trailing-whitespace.enable = true;
        end-of-file-fixer.enable = true;
      };
    };

    devShells.default = pkgs.mkShell {
      name = "nixbeans-dev";

      inputsFrom = [ config.pre-commit.devShell ];

      packages = with pkgs; [
        nixfmt
        statix
        deadnix
        nil
      ];

      shellHook = ''
        echo "Ambiente NixBeans carregado com pre-commit hooks ativos!"
      '';
    };
  };
}
