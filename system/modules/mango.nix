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
        target = "${config.my.paths.nixos_config_dir}/dotfiles/mango/config.conf";
        origin = pkgs.writeText "config.conf" ''
          source=~/.config/mango/main.toml
          source=~/.config/mango/hosts/${hostName}.toml
        '';
        create_parent_dir = false;
      }
    ];
  };
}
