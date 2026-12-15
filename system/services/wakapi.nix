{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "wakapi";
  cfg = config.my.services.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.services.${service} = {
      host = config.services.wakapi.settings.server.listen_ipv4;
      port = config.services.wakapi.settings.server.port;
    };

    services.wakapi = {
      enable = true;
      package = pkgs-stable.wakapi;
      settings = {
        server = {
          listen_ipv4 = "127.0.0.1";
          listen_ipv6 = "-"; # disabled
          listen_socket = "-"; # disabled
          port = 3001;
          public_url = "${cfg.prefix}.${config.my.home_lab.baseDomain}";
        };
      };
    };
  };
}
