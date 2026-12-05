{
  inputs,
  system,
  ...
}:
let
  nixpkgs = inputs.nixpkgs;
  lib = nixpkgs.lib;
  pkgs = nixpkgs.legacyPackages.${system};
in
{
  makeWrapper =
    {
      package,
      package_exec,
      script ? "",
      extra_flags ? "",
    }:
    pkgs.symlinkJoin {
      name = package;
      paths = [
        (pkgs.writers.writeBashBin package_exec (
          script
          + ''
            exec ${package}/bin/${package_exec} ${extra_flags} "$@"
          ''
        ))
        package
      ];
    };

  makeServiceOption = service: {
    my.services.${service} = {
      enable = lib.mkEnableOption "enable ${service}";
      auto-proxy = lib.mkEnableOption "automaticaly proxy";
      prefix = lib.mkOption {
        type = lib.types.str;
      };
      host = lib.mkOption {
        type = lib.types.str;
      };
      port = lib.mkOption {
        type = lib.types.int;
      };
      category = lib.mkOption {
        type = lib.types.str;
      };
    };
  };
}
