{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "vaultwarden";
  cfg = config.my.services.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.services.${service} = {
      host = config.services.${service}.config.ROCKET_ADDRESS;
      port = config.services.${service}.config.ROCKET_PORT;
    };

    services.${service} = {
      enable = true;
      package = pkgs-stable.vaultwarden;
      config = {
        ROCKET_PORT = 8222;
        ROCKET_ADDRESS = "127.0.0.1";
      };
    };

    services.nginx = {
      upstreams.vaultwarden.servers."${cfg.host}:${lib.toString cfg.port}" = { };
    };
  };
}
