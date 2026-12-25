{
  config,
  lib,
  pkgs,
  user,
  ...
}:
let
  paths = config.my.paths;

  # NOTE: https://gitlab.freedesktop.org/xdg/xdg-user-dirs/blob/master/man/user-dirs.dirs.xml
  user_dirs = {
    DESKTOP = "desktop";
    DOCUMENTS = "documents";
    DOWNLOAD = "downloads";
    MUSIC = "music";
    PICTURES = "pictures";
    PROJECTS = "projects";
    PUBLICSHARE = "public";
    TEMPLATES = "templates";
    VIDEOS = "videos";
  };
in
{
  options =
    let
      mkPathOpt =
        default:
        lib.mkOption {
          type = lib.types.path;
          default = default;
        };
    in
    {
      my.paths = {
        home = mkPathOpt "/home/ivan";
        nixos_config_dir = mkPathOpt "/etc/nixos";

        xdg =
          let
            one_xdg_opt = name: { "${name}_dir" = mkPathOpt "${paths.home}/${name}"; };
          in
          {
            config_dir = mkPathOpt "/etc/xdg";
            config_home = mkPathOpt "${paths.home}/.config";
            cache_home = mkPathOpt "${paths.home}/.cache";
            data_home = mkPathOpt "${paths.home}/.local/share";
            state_home = mkPathOpt "${paths.home}/.local/state";
          }
          // lib.foldl (acc: elem: (one_xdg_opt elem) // acc) { } (lib.attrValues user_dirs);
      };
    };

  config = lib.mkMerge [
    {
      environment.systemPackages = with pkgs; [ xdg-user-dirs ];
      my.symlinks = [
        {
          target = "${paths.xdg.config_home}/user-dirs.dirs";
          origin = pkgs.writeText "user-dirs.dirs" (
            lib.concatStringsSep "\n" (
              lib.mapAttrsToList (
                name: value: ''XDG_${name}_DIR="${config.my.paths.xdg."${value}_dir"}"''
              ) user_dirs
            )
          );
        }
        {
          target = "${paths.xdg.config_home}/user-dirs.conf";
          origin = pkgs.writeText "user-dirs.conf" "enabled=False"; # prevent xdg-user-dirs update to change values
        }
      ];

      environment.sessionVariables = lib.mapAttrs' (
        name: value: lib.nameValuePair "XDG_${name}_DIR" config.my.paths.xdg."${value}_dir"
      ) user_dirs;

      my.dirs =
        let
          one_dir = name: {
            target = config.my.paths.xdg."${name}_dir";
            force = true;
            user = user;
            group = "users";
            permissions = "755";
          };
        in
        lib.mapAttrsToList (name: value: one_dir value) user_dirs;
    }

    {
      # follow XDG base dir specification https://wiki.archlinux.org/title/XDG_Base_Directory
      environment.sessionVariables = {
        XDG_CONFIG_DIR = "${paths.xdg.config_dir}";
        XDG_CONFIG_HOME = "${paths.xdg.config_home}";
        XDG_CACHE_HOME = "${paths.xdg.cache_home}";
        XDG_DATA_HOME = "${paths.xdg.data_home}";
        XDG_STATE_HOME = "${paths.xdg.state_home}";

        # partialy suported
        CARGO_HOME = "${paths.xdg.cache_home}/cargo";
        CUDA_CACHE_PATH = "${paths.xdg.cache_home}/nv";
        GNUPGHOME = "${paths.xdg.data_home}/gnupg";
        HISTFILE = "${paths.xdg.state_home}/bash/history";
        NPM_CONFIG_USERCONFIG = "${paths.xdg.config_home}/npm/npmrc";
        PASSWORD_STORE_DIR = "${paths.xdg.data_home}/pass";
        RUSTUP_HOME = "${paths.xdg.data_home}/rustup";
        W3M_DIR = "${paths.xdg.state_home}/w3m";
        WAKATIME_HOME = "${paths.xdg.data_home}/wakatime";
        WGETRC = "${paths.xdg.config_home}/wgetrc";
        XCOMPOSECACHE = "${paths.xdg.config_home}/X11/xcompose";
        XCOMPOSEFILE = "${paths.xdg.config_home}/X11/xcompose";
        _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${paths.xdg.config_home}/java"; # FIXME: not working
      };

      my.symlinks = [
        {
          target = "${config.environment.sessionVariables.NPM_CONFIG_USERCONFIG}";
          origin = pkgs.writeText "npmrc" ''
            prefix=${paths.xdg.data_home}/npm
            cache=${paths.xdg.cache_home}/npm
            init-module=${paths.xdg.config_home}/npm/config/npm-init.js
            logs-dir=${paths.xdg.state_home}/npm/logs
          '';
        }
        {
          target = "${config.environment.sessionVariables.WGETRC}";
          origin = pkgs.writeText "wgetrc" ''
            hsts-file = ${paths.xdg.data_home}/wget-hsts
          '';
        }
      ];
    }

    {
      nix.settings.use-xdg-base-directories = true;
    }
  ];
}
