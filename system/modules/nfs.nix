{
  lib,
  config,
  user,
  ...
}:
let
  networking = config.my.networking;
in
{
  config = lib.mkMerge [
    (lib.mkIf config.home-manager.users.${user}.my.module_home_lab.enable {
      networking.firewall.interfaces."${networking.wireguard.interface}".allowedTCPPorts = [ 2049 ];

      services.nfs.server = {
        enable = true;
        exports = {
          "/data" = {
            "${networking.wireguard.subnet}" = [
              "insecure"
              "rw"
              "sync"
              "no_subtree_check"
            ];
          };
        };
      };
    })

    (lib.mkIf config.home-manager.users.${user}.my.module_mango.enable {
      boot.supportedFilesystems = {
        nfs = true;
      };

      fileSystems = {
        "/data" = {
          device = "10.0.0.69:/data"; # TODO: add option for server ip
          fsType = "nfs4";

          # only mount when accessed
          options = [
            "x-systemd.automount"
            "noauto"
            "x-systemd.idle-timeout=300" # disconnect after 300s (5 min)
          ];
        };
      };
    })
  ];
}
