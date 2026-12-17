{ ... }:

{
  perSystem = { makeNixbeans, ... }: {
    packages = {
      default = makeNixbeans { };
      nixbeans = makeNixbeans { };
    };
  };
}

