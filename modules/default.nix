{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.programs.nixbeans;

  # Detecta automaticamente a versão principal a partir do pacote (ex: "24.0" -> "24")
  detectedMajorVersion = head (splitString "." (getVersion cfg.package));

  wrappedNetbeans = pkgs.symlinkJoin {
    name = "nixbeans-wrapped";
    paths = [ cfg.package ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/netbeans \
        ${optionalString (cfg.jdk != null) ''--add-flags "--jdkhome ${cfg.jdk}"''} \
        ${optionalString (cfg.theme != null) ''--add-flags "--laf ${cfg.theme}"''} \
        ${concatMapStringsSep " " (f: ''--add-flags "${f}"'') cfg.extraFlags} \
        ${concatMapStringsSep " " (a: ''--add-flags "-J${a}"'') cfg.jvmArgs}
    '';
  };

  pluginFiles = listToAttrs (map (plugin: {
    name = ".netbeans/${cfg.majorVersion}/update/download/${plugin.name}.nbm";
    value = { source = plugin.src; };
  }) cfg.plugins);

in {
  options.programs.nixbeans = {
    enable = mkEnableOption "Apache NetBeans configurado via NixBeans";

    package = mkOption {
      type = types.package;
      default = pkgs.netbeans;
      description = "Pacote base do NetBeans.";
    };

    majorVersion = mkOption {
      type = types.str;
      default = detectedMajorVersion;
      description = "Versão principal usada em ~/.netbeans/<versão>. Detectada automaticamente por padrão.";
    };

    jdk = mkOption {
      type = types.nullOr types.package;
      default = pkgs.jdk21;
      description = "JDK padrão para executar a IDE.";
    };

    theme = mkOption {
      type = types.nullOr types.str;
      default = "FlatLafDark";
      description = "Look and Feel da interface.";
    };

    jvmArgs = mkOption {
      type = types.listOf types.str;
      default = [ "-Xmx4g" ];
      description = "Argumentos da JVM (sem -J).";
    };

    extraFlags = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Flags extras de linha de comando do NetBeans.";
    };

    plugins = mkOption {
      type = types.listOf (types.submodule {
        options = {
          name = mkOption { type = types.str; };
          src = mkOption { type = types.path; };
        };
      });
      default = [];
      description = "Plugins .nbm para instalação automática.";
    };

    configDir = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Diretório de configuração exportado do NetBeans.";
    };
  };

  config = mkIf cfg.enable {
    home.packages = [ wrappedNetbeans ];

    home.file = mkMerge [
      pluginFiles
      (mkIf (cfg.configDir != null) {
        ".netbeans/${cfg.majorVersion}/config" = {
          source = cfg.configDir;
          recursive = true;
        };
      })
    ];
  };
}

