# NixBeans

Configuração declarativa e modular para o Apache NetBeans usando Nix Flakes e Home Manager.

## Funcionalidades

• Wrapper declarativo: Configura JDK padrão, tema (Look and Feel), argumentos da JVM (-Xmx, escala HiDPI) e flags extras sem editar arquivos manuais.
• Gerenciamento de plugins (.nbm): Instala plugins automaticamente na inicialização da IDE via fetchurl ou caminhos locais.
• Sincronização de preferências: Vincula seu diretório config/ exportado ou gera arquivos .properties individuais dentro de ~/.netbeans/<versão>/config/.
• Modo Standalone (nix run): Permite testar ou rodar o NetBeans pré-configurado sem instalar no sistema.

## Teste Rápido (Sem Instalação)

Para executar o pacote padrão diretamente via Flakes:
bash
nix run github:seu-usuario/nixbeans
Use o código com cuidado.
Ou apontando para uma versão estável específica (via Git tag):
bash
nix run github:seu-usuario/nixbeans/v1.0.0
Use o código com cuidado.

## Instalação com Home Manager


### 1. Adicione o nixbeans aos inputs do seu flake.nix
``` nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";

    # Última versão (main)
    nixbeans.url = "github:seu-usuario/nixbeans";

    # Ou trave em uma versão estável usando uma tag:
    # nixbeans.url = "github:seu-usuario/nixbeans/v1.0.0";
  };

  outputs = { nixpkgs, home-manager, nixbeans, ... }: {
    homeConfigurations."seu-usuario" = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      modules = [
        nixbeans.homeManagerModules.default
        ./home.nix
      ];
    };
  };
}
```
Use o código com cuidado.

### 2. Configure o módulo no seu home.nix
``` nix
{ pkgs, ... }:

{
  programs.nixbeans = {
    enable = true;
    jdk = pkgs.jdk21;
    theme = "FlatLafDark";

    jvmArgs = [
      "-Xmx4g"
      "-Dsun.java2d.uiScale=1.25"
    ];

    extraFlags = [ ];

    # Pasta exportada via Tools > Options > Export (descompactada)
    # configDir = ./dotfiles/netbeans/config;

    # Arquivos individuais dentro de ~/.netbeans/<versão>/config/
    extraConfigFiles = {
      "Preferences/org/netbeans/modules/editor.properties" = ''
        tab-size=4
      '';
    };

    # Plugins .nbm externos
    plugins = [
      # {
      #   name = "meu-plugin";
      #   src = pkgs.fetchurl {
      #     url = "https://exemplo.com/plugin.nbm";
      #     sha256 = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
      #   };
      # }
    ];
  };
}
```
Use o código com cuidado.

## Referência de Opções (programs.nixbeans)


Opção	Tipo	Padrão	Descrição
enable
	bool	false	Habilita o Apache NetBeans gerenciado pelo NixBeans.
package
	package	pkgs.netbeans	Pacote base do NetBeans utilizado.
majorVersion
	str	auto	Versão principal usada em ~/.netbeans/<versão> (detectada automaticamente do pacote).
jdk
	nullOr package	pkgs.jdk21	JDK padrão passado via --jdkhome.
theme
	nullOr str	"FlatLafDark"	Look and Feel da interface (FlatLafDark, FlatLafLight, GTK, etc.).
jvmArgs
	listOf str	[ "-Xmx4g" ]	Argumentos passados para a JVM (o prefixo -J é adicionado automaticamente).
extraFlags
	listOf str	[ ]	Flags adicionais de linha de comando passadas ao executável netbeans.
plugins
	listOf submodule	[ ]	Lista de { name, src; } com arquivos .nbm instalados em update/download/.
configDir
	nullOr path	null	Caminho para uma pasta config/ exportada do NetBeans.
extraConfigFiles
	attrsOf lines	{ }	Arquivos gravados diretamente em ~/.netbeans/<versão>/config/<caminho>.


## Desenvolvimento e Contribuição

Este repositório utiliza flake-parts, direnv e git-hooks.nix.
bash
### Entra no ambiente de desenvolvimento (ou use `direnv allow`)
`nix develop`

### Formata todos os arquivos .nix
`nix fmt`

### Executa todos os testes, linters (statix, deadnix) e hooks
`nix flake check`

Use o código com cuidado.
