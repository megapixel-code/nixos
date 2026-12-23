{
  config,
  pkgs,
  lib,
  user,
  ...
}:
{
  config = lib.mkIf config.home-manager.users.${user}.my.pkgs.utilities.system.enable {
    programs.gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-tty; # used to read passwords
    };

    environment.systemPackages = with pkgs; [ gnupg ];

    my.symlinks =
      let
        toKeyValue =
          settings:
          lib.generators.toKeyValue {
            mkKeyValue =
              key: value: if lib.isString value then "${key} ${value}" else lib.optionalString value key;
            listsAsDuplicateKeys = true;
          } settings;

        settings = {
          use-agent = true;
        };
      in
      [
        {
          target = "${config.environment.sessionVariables.GNUPGHOME}/gpg.conf";
          origin = pkgs.writeText "gpg.conf" (toKeyValue settings);
          user = user;
        }
      ];
  };
}
