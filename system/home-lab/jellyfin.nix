{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "jellyfin";
  home-lab = config.my.home-lab;
  cfg = home-lab.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.home-lab.${service} = {
      host = "127.0.0.1";
      port = 8096;
    };

    services.${service} = {
      enable = true;
      openFirewall = false;
      package = pkgs-stable.jellyfin;
    };
  };
}
