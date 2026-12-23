{
  config,
  lib,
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
      cfg = config.my.paths;
    in
    {
      # follow XDG base dir specification https://wiki.archlinux.org/title/XDG_Base_Directory
      environment.sessionVariables = {
        XDG_CONFIG_DIR = "${cfg.xdg.config_dir}";
        XDG_CONFIG_HOME = "${cfg.xdg.config_home}";
        XDG_CACHE_HOME = "${cfg.xdg.cache_home}";
        XDG_DATA_HOME = "${cfg.xdg.data_home}";
        XDG_STATE_HOME = "${cfg.xdg.state_home}";
        XDG_PICTURES_DIR = "${cfg.xdg.pictures_dir}";
        XDG_DOWNLOAD_DIR = "${cfg.xdg.download_dir}";

        # partialy suported
        CARGO_HOME = "${cfg.xdg.cache_home}/cargo";
        CUDA_CACHE_PATH = "${cfg.xdg.cache_home}/nv";
        GNUPGHOME = "${cfg.xdg.data_home}/gnupg"; # NOTE: look in gnupg.nix
        HISTFILE = "${cfg.xdg.state_home}/bash/history";
        NPM_CONFIG_USERCONFIG = "${cfg.xdg.config_home}/npm/npmrc"; # NOTE: look in xdg-desktop.nix
        PASSWORD_STORE_DIR = "${cfg.xdg.data_home}/pass";
        RUSTUP_HOME = "${cfg.xdg.data_home}/rustup";
        W3M_DIR = "${cfg.xdg.state_home}/w3m";
        WAKATIME_HOME = "${cfg.xdg.data_home}/wakatime";
        WGETRC = "${cfg.xdg.config_home}/wgetrc"; # NOTE: look in xdg-desktop.nix
        XCOMPOSECACHE = "${cfg.xdg.config_home}/X11/xcompose";
        XCOMPOSEFILE = "${cfg.xdg.config_home}/X11/xcompose";
        _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${cfg.xdg.config_home}/java"; # FIXME: not working
      };
    };
}
