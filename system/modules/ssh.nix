{
  config,
  user,
  hostName,
  lib,
  allServerHostNames,
  allPersonalHostNames,
  ...
}:
{
  # TODO: use program.ssh ?
  config = lib.mkMerge [
    (lib.mkIf (config.home-manager.users.${user}.my.module_ssh.config == "server") {
      # server config
      networking.firewall.allowedTCPPorts = lib.mkIf (
        !(hostName == "router")
      ) config.services.openssh.ports;
      networking.firewall.interfaces."${config.my.networking.router.bridge_name}".allowedTCPPorts =
        lib.mkIf (hostName == "router")
          config.services.openssh.ports;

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

    (lib.mkIf (config.home-manager.users.${user}.my.module_ssh.config == "personal") {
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
      sops.secrets."ssh/publicKeys/servers" = { };
      sops.templates."known_hosts" = {
        content =
          let
            allToString = lib.concatStringsSep "\n" (
              map (
                ServerHostName: "${ServerHostName} ${config.sops.placeholder."ssh/publicKeys/servers"}"
              ) allServerHostNames
            );
          in
          ''
            ${allToString}
          '';
        path = "/home/${user}/.ssh/known_hosts";
        mode = "440";
        group = "wheel";
      };

      services.openssh = {
        enable = false;
      };
    })
  ];
}
