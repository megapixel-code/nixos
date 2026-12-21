{
  lib,
  config,
  hostName,
  pkgs,
  user,
  ...
}:
{
  config = lib.mkIf config.home-manager.users.${user}.my.module_mango.enable {
    my.symlinks = [
      {
        target = "/etc/nixos/dotfiles/mango/config.conf"; # TODO: variabe path
        origin = pkgs.writeText "config.conf" ''
          source=~/.config/mango/main.toml
          source=~/.config/mango/hosts/${hostName}.toml
        '';
        create_parent_dir = false;
      }
    ];
  };
}
