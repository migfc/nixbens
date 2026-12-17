{ config, lib, ... }:

let
  cfg = config.programs.nixbeans;

  pluginSubmodule = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.str;
        description = "Nome identificador do plugin (sem extensão .nbm).";
      };
      src = lib.mkOption {
        type = lib.types.path;
        description = "Caminho ou derivação (fetchurl) do arquivo .nbm.";
      };
    };
  };

  pluginFiles = lib.listToAttrs (
    map (plugin: {
      name = ".netbeans/${cfg.majorVersion}/update/download/${plugin.name}.nbm";
      value = {
        inherit (plugin) src;
      };
    }) cfg.plugins
  );
in
{
  options.programs.nixbeans.plugins = lib.mkOption {
    type = lib.types.listOf pluginSubmodule;
    default = [ ];
    description = "Lista de plugins .nbm para instalação automática.";
  };

  config = lib.mkIf (cfg.enable && cfg.plugins != [ ]) {
    home.file = pluginFiles;
  };
}
