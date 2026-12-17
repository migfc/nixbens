{ config, lib, ... }:

let
  cfg = config.programs.nixbeans;
in
{
  options.programs.nixbeans = {
    configDir = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Diretório de configuração exportado do NetBeans.";
    };

    extraConfigFiles = lib.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      example = {
        "Preferences/org/netbeans/modules/editor.properties" = ''
          tab-size=4
        '';
      };
      description = "Arquivos individuais gravados dentro de ~/.netbeans/<versão>/config/.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.file = lib.mkMerge [
      (lib.mkIf (cfg.configDir != null) {
        ".netbeans/${cfg.majorVersion}/config" = {
          source = cfg.configDir;
          recursive = true;
        };
      })
      (lib.mapAttrs' (
        path: text:
        lib.nameValuePair ".netbeans/${cfg.majorVersion}/config/${path}" {
          inherit text;
        }
      ) cfg.extraConfigFiles)
    ];
  };
}
