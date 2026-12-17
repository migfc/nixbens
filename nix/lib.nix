_:

{
  perSystem =
    { pkgs, lib, ... }:
    let
      makeNixbeans =
        {
          package ? pkgs.netbeans,
          jdk ? pkgs.jdk21,
          theme ? "FlatLafDark",
          jvmArgs ? [ "-Xmx4g" ],
          extraFlags ? [ ],
        }:
        pkgs.symlinkJoin {
          name = "nixbeans";
          paths = [ package ];
          buildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/netbeans \
              ${lib.optionalString (jdk != null) ''--add-flags "--jdkhome ${jdk}"''} \
              ${lib.optionalString (theme != null) ''--add-flags "--laf ${theme}"''} \
              ${lib.concatMapStringsSep " " (f: ''--add-flags "${f}"'') extraFlags} \
              ${lib.concatMapStringsSep " " (a: ''--add-flags "-J${a}"'') jvmArgs}
          '';
        };
    in
    {
      _module.args.makeNixbeans = makeNixbeans;
      legacyPackages.makeNixbeans = makeNixbeans;
    };
}
