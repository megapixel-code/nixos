{
  lib,
  user,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "nextcloud";
  hl = config.my.home_lab;
  cfg = config.my.services.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    services.${service} = {
      enable = true;
      configureRedis = true; # caching
      https = true;
      hostName = "${cfg.prefix}.${hl.baseDomain}";
      package = pkgs-stable.nextcloud35;
      database.createLocally = true;

      autoUpdateApps.enable = true;
      extraAppsEnable = true;
      extraApps = with config.services.nextcloud.package.packages.apps; {
        inherit
          calendar
          contacts
          notes
          ;
      };

      settings = {
        maintenance_window_start = 1;
        default_phone_region = "FR";
        log_type = "systemd";
        serverid = 0;
      };

      config = {
        dbtype = "pgsql";
      };
    };

    services.nginx.virtualHosts = {
      "${config.services.${service}.hostName}" = {
        useACMEHost = hl.baseDomain;
        forceSSL = true;
      };
    };
  };
}
