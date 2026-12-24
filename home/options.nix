{
  lib,
  hostName,
  allHostNames,
  ...
}:
{
  options = {
    my = {
      module_mango.enable = lib.mkEnableOption "enable mangowc";

      module_home_lab.enable = lib.mkEnableOption "enable services";
      module_router.enable = lib.mkEnableOption "enable router";

      module_auto_upgrade.enable = lib.mkEnableOption "enable auto-upgrade";
      module_bluetooth.enable = lib.mkEnableOption "enable bluetooth";
      module_audio.enable = lib.mkEnableOption "enable audio";
      module_printing.enable = lib.mkEnableOption "enable printing";
      module_powersave = {
        enable = lib.mkEnableOption "enable powersave";
        hard_drives = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf lib.types.str);
          default = null;
          example = [ "sd[a-z]" ];
          description = "masks to rotational hard drive devices (https://wiki.nixos.org/wiki/Power_Management)";
        };
        cpu_type = lib.mkOption {
          type = lib.types.enum [
            "intel"
          ];
          description = "cpu compatibility";
        };
        gpu_type = lib.mkOption {
          type = lib.types.enum [
            "nvidia"
          ];
          description = "gpu compatibility";
        };
      };

      module_ssh.config = lib.mkOption {
        type = lib.types.enum [
          "server"
          "personal"
          "none"
        ];
        description = "type of ssh config";
      };
      module_wireguard.config = lib.mkOption {
        type = lib.types.enum [
          "server"
          "personal"
          "none"
        ];
        description = "type of wireguard config";
      };

      pkgs = {
        apps.enable = lib.mkEnableOption "enable apps";
        editors.enable = lib.mkEnableOption "enable video/image/... editors";
        games.enable = lib.mkEnableOption "enable games";

        utilities = {
          system.enable = lib.mkEnableOption "enable system-utilities";
          user.enable = lib.mkEnableOption "enable user-utilities";
        };
      };
    };
  };

  config =
    let
      server = [ "server" ];
      router = [ "router" ];
      nixos-main = [ "nixos-main" ];
      nixos-school = [ "nixos-school" ];

      main = (nixos-main ++ nixos-school);
      all = (main ++ server ++ router);

      select = hostnames: (lib.any (x: x == hostName) hostnames);
    in
    {
      assertions = [
        {
          assertion = lib.allUnique all;
          message = "variable 'all' should be unique: got [ \"${lib.concatStringsSep "\" \"" all}\" ]";
        }
        {
          assertion =
            let
              exist = hostname: (lib.any (x: x == hostname) allHostNames);
            in
            lib.foldl' (acc: elem: (exist elem) && acc) true all;
          message = "all should only contain existing hostnames";
        }
      ];

      my = {
        module_mango.enable = select main;

        module_home_lab.enable = select server;
        module_router.enable = select router;

        module_auto_upgrade.enable = select (server ++ router);
        module_bluetooth.enable = select main;
        module_audio.enable = select main;
        module_printing.enable = select main;
        module_powersave = {
          enable = select all;
          hard_drives = lib.mkIf (select (router ++ server)) [ "sd[a-z]" ];
          cpu_type = if (select (nixos-school ++ nixos-main ++ router ++ server)) then "intel" else null;
          gpu_type = if (select nixos-main) then "nvidia" else null;
        };

        module_ssh.config =
          if (select main) then
            "personal"
          else if (select (router ++ server)) then
            "server"
          else
            "none";
        module_wireguard.config =
          if (select main) then
            "personal"
          else if (select server) then
            "server"
          else
            "none";

        pkgs = {
          apps.enable = select main;
          editors.enable = select main;
          games.enable = select nixos-main;

          utilities = {
            system.enable = select all;
            user.enable = select main;
          };
        };
      };
    };
}
