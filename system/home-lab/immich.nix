{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "immich";
  home-lab = config.my.home-lab;
  cfg = home-lab.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.home-lab.${service} = {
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
