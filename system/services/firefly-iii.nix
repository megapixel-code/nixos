{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "firefly";
  cfg = config.my.services.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.services.${service} = {
      host = "127.0.0.1";
      port = 9080;
    };

    sops.secrets."firefly/key" = {
      owner = config.services.firefly-iii.user;
    };

    services.firefly-iii = {
      enable = true;
      package = pkgs-stable.firefly-iii;
      virtualHost = "127.0.0.1";
      enableNginx = true;
      settings = {
        TRUSTED_PROXIES = "*";
        APP_KEY_FILE = config.sops.secrets."firefly/key".path;
      };
    };

    services.nginx.virtualHosts.${config.services.firefly-iii.virtualHost}.listen = [
      {
        addr = cfg.host;
        port = cfg.port;
      }
    ];
  };
}
