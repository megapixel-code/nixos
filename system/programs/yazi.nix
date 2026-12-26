{
  config,
  pkgs,
  lib,
  user,
  ...
}:
{
  config =
    let
      paths = config.my.paths;
      plugins = with pkgs.yaziPlugins; {
        inherit wl-clipboard;
        inherit chmod;
        inherit restore;
        inherit compress;
        inherit full-border;
        inherit yatline;
        inherit git;
        inherit mount;
        inherit sudo;
      };
    in
    {
      environment.systemPackages = with pkgs; [
        (yazi.override {
          extraPackages = with pkgs; [
            udisks # dependency of mount plugin
            util-linux # dependency of mount plugin
            trash-cli # dependency of restore plugin
            git
            nushell # sudo
            gnutar # compress
            zip # compress
            rar # compress
            _7zip-zstd # compress
          ];
        })
      ];
      my.symlinks =
        let
          one_symlink = target: origin: {
            inherit target;
            inherit origin;
            inherit user;
            create_parent_dir = true;
            force = true;
          };
          yazify = name: if (lib.hasSuffix ".yazi" name) then name else "${name}.yazi";
        in
        lib.mapAttrsToList (
          name: value: one_symlink "${paths.nixos_config_dir}/dotfiles/yazi/plugins/${yazify name}" "${value}"
        ) plugins;
    };
}
