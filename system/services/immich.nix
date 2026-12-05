{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "immich";
  cfg = config.my.services.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.services.${service} = {
      port = config.services.immich.port;
      host = config.services.immich.host;
    };

    services.${service} = {
      enable = true;
      package = pkgs-stable.immich;
      host = "127.0.0.1";
      openFirewall = false;
    };
  };
}
