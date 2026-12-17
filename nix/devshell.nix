{ ... }:

{
  perSystem = { pkgs, ... }: {
    # Permite formatar todo o repositório simplesmente rodando `nix fmt`
    formatter = pkgs.nixfmt-rfc-style;

    # Ambiente de desenvolvimento carregado com `nix develop`
    devShells.default = pkgs.mkShell {
      name = "nixbeans-dev";

      packages = with pkgs; [
        nixfmt-rfc-style # Formatador oficial do Nix (ou troque por `alejandra`)
        statix           # Linter para boas práticas e antipadrões Nix
        deadnix          # Detecta variáveis, argumentos e códigos mortos
        nil              # Language Server (LSP) para autocomplete no editor
      ];

      shellHook = ''
        echo "Ambiente NixBeans carregado!"
        echo "Comandos úteis: nix fmt | statix check . | deadnix ."
      '';
    };
  };
}

