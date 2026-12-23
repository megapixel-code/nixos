{
  config,
  lib,
  pkgs,
  ...
}:
{
  options = {
    my.paths = {
      home = lib.mkOption {
        type = lib.types.path;
        default = "/home/ivan";
      };
      nixos_config_dir = lib.mkOption {
        type = lib.types.path;
        default = "/etc/nixos";
      };

      xdg = {
        config_dir = lib.mkOption {
          type = lib.types.path;
          default = "/etc/xdg";
        };
        config_home = lib.mkOption {
          type = lib.types.path;
          default = "${config.my.paths.home}/.config";
        };
        cache_home = lib.mkOption {
          type = lib.types.path;
          default = "${config.my.paths.home}/.cache";
        };
        data_home = lib.mkOption {
          type = lib.types.path;
          default = "${config.my.paths.home}/.local/share";
        };
        state_home = lib.mkOption {
          type = lib.types.path;
          default = "${config.my.paths.home}/.local/state";
        };
        pictures_dir = lib.mkOption {
          type = lib.types.path;
          default = "${config.my.paths.home}/pictures";
        };
        download_dir = lib.mkOption {
          type = lib.types.path;
          default = "${config.my.paths.home}/downloads";
        };
      };
    };
  };
  config =
    let
      paths = config.my.paths;
    in
    {
      # follow XDG base dir specification https://wiki.archlinux.org/title/XDG_Base_Directory
      environment.sessionVariables = {
        XDG_CONFIG_DIR = "${paths.xdg.config_dir}";
        XDG_CONFIG_HOME = "${paths.xdg.config_home}";
        XDG_CACHE_HOME = "${paths.xdg.cache_home}";
        XDG_DATA_HOME = "${paths.xdg.data_home}";
        XDG_STATE_HOME = "${paths.xdg.state_home}";
        XDG_PICTURES_DIR = "${paths.xdg.pictures_dir}";
        XDG_DOWNLOAD_DIR = "${paths.xdg.download_dir}";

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

      nix.settings.use-xdg-base-directories = true;
    };
}
