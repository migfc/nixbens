{ ... }:

{
  perSystem = { pkgs, self', ... }: {
    checks = {
      default = pkgs.runCommand "test-nixbeans-wrapper" { } ''
        test -x ${self'.packages.default}/bin/netbeans
        ${self'.packages.default}/bin/netbeans --help > /dev/null
        touch $out
      '';
    };
  };
}

