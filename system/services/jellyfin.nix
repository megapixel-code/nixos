{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "jellyfin";
  cfg = config.my.services.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.services.${service} = {
      host = "127.0.0.1";
      port = 8096;
    };

    services.${service} = {
      enable = true;
      openFirewall = false;
      group = "data";
      package = pkgs-stable.jellyfin;
    };
  };
}
