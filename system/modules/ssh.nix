{
  config,
  user,
  hostName,
  lib,
  pkgs-stable,
  allServerHostNames,
  allPersonalHostNames,
  ...
}:
let
  cfg_type = config.home-manager.users.${user}.my.module_ssh.config;
in
{
  config = lib.mkMerge [
    (lib.mkIf (cfg_type == "server") {
      # server config
      my.services.fail2ban.enable = true;

      networking.firewall = {
        allowedTCPPorts = lib.mkIf (hostName != "router") config.services.openssh.ports;
        interfaces."${config.my.networking.router.bridge_name}".allowedTCPPorts = lib.mkIf (
          hostName == "router"
        ) config.services.openssh.ports;
      };

      sops.secrets."ssh/privateKeys/servers" = { };
      services.openssh = {
        enable = true;
        openFirewall = false;
        hostKeys = [ ]; # unset this opt to not generate keys

        # added in the config in /etc/ssh/sshd_config
        settings = {
          PasswordAuthentication = false;
          PermitRootLogin = "no";
          HostKey = config.sops.secrets."ssh/privateKeys/servers".path;
        };
      };

      sops.secrets."ssh/publicKeys/personal" = { };
      sops.templates."${user}" = {
        content =
          let
            allToString = lib.concatStringsSep "\n" (
              map (
                personalHostName: "${config.sops.placeholder."ssh/publicKeys/personal"} ${user}@${personalHostName}"
              ) allPersonalHostNames
            );
          in
          ''
            ${allToString}
          '';
        path = "/etc/ssh/authorized_keys.d/${user}";
        mode = "440";
        group = "wheel";
      };
    })

    (lib.mkIf (cfg_type == "personal") {
      # user config
      sops.secrets."ssh/publicKeys/personal" = { };
      sops.templates."id_ed25519.pub" = {
        content = ''
          ${config.sops.placeholder."ssh/publicKeys/personal"} ${user}@${hostName}
        '';
        path = "/home/${user}/.ssh/id_ed25519.pub";
        mode = "440";
        group = "wheel";
      };
      sops.secrets."ssh/privateKeys/personal" = {
        path = "/home/${user}/.ssh/id_ed25519";
        mode = "440";
        group = "wheel";
      };

      programs.ssh = {
        package = pkgs-stable.openssh;
        knownHosts = {
          servers = {
            hostNames = allServerHostNames;
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGOLBQ+n8janwFcHTsT1IP0dWOc0q4whQ9p/A46FWW3f";
          };
        };
      };

      services.openssh = {
        enable = false;
      };
    })
  ];
}
