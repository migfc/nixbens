{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.nixbeans;
  detectedMajorVersion = lib.head (lib.splitString "." (lib.getVersion cfg.package));

  wrappedNetbeans = pkgs.symlinkJoin {
    name = "nixbeans-wrapped";
    paths = [ cfg.package ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/netbeans \
        ${lib.optionalString (cfg.jdk != null) ''--add-flags "--jdkhome ${cfg.jdk}"''} \
        ${lib.optionalString (cfg.theme != null) ''--add-flags "--laf ${cfg.theme}"''} \
        ${lib.concatMapStringsSep " " (f: ''--add-flags "${f}"'') cfg.extraFlags} \
        ${lib.concatMapStringsSep " " (a: ''--add-flags "-J${a}"'') cfg.jvmArgs}
    '';
  };
in
{
  options.programs.nixbeans = {
    enable = lib.mkEnableOption "Apache NetBeans configurado via NixBeans";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.netbeans;
      description = "Pacote base do NetBeans.";
    };

    majorVersion = lib.mkOption {
      type = lib.types.str;
      default = detectedMajorVersion;
      description = "Versão principal usada em ~/.netbeans/<versão>.";
    };

    jdk = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.jdk21;
      description = "JDK padrão para executar a IDE.";
    };

    theme = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "FlatLafDark";
      description = "Look and Feel da interface.";
    };

    jvmArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "-Xmx4g" ];
      description = "Argumentos da JVM (sem -J).";
    };

    extraFlags = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Flags extras de linha de comando do NetBeans.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ wrappedNetbeans ];
  };
}
