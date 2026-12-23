{
  pkgs,
  ...
}:
{
  environment = {
    shellAliases = {
      # removes base aliases added by nix
      l = null;
      ls = null;
      ll = null;
    };

    # TODO: maybe split this into a file named xdg_base_directory.nix ?
    # TODO: xdg
    sessionVariables = {
      ### follow XDG base dir specification https://wiki.archlinux.org/title/XDG_Base_Directory

      # main
      NIXOS_CONFIG_DIR = "/etc/nixos";
      XDG_CONFIG_DIR = "/etc/xdg";
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_CACHE_HOME = "$HOME/.cache";
      XDG_DATA_HOME = "$HOME/.local/share";
      XDG_STATE_HOME = "$HOME/.local/state";
      XDG_PICTURES_DIR = "$HOME/pictures";
      XDG_DOWNLOAD_DIR = "$HOME/downloads";

      # partialy suported
      CARGO_HOME = "$XDG_CACHE_HOME/cargo";
      CUDA_CACHE_PATH = "$XDG_CACHE_HOME/nv";
      # TODO: GNUPGHOME change to xdg_data_home
      GNUPGHOME = "/home/ivan/.local/share/gnupg"; # NOTE: look in gnupg.nix
      HISTFILE = "$XDG_STATE_HOME/bash/history";
      NPM_CONFIG_USERCONFIG = "$XDG_CONFIG_HOME/npm/npmrc"; # NOTE: look in xdg-desktop.nix
      PASSWORD_STORE_DIR = "$XDG_DATA_HOME/pass";
      RUSTUP_HOME = "$XDG_DATA_HOME/rustup";
      W3M_DIR = "$XDG_STATE_HOME/w3m";
      WGETRC = "$XDG_CONFIG_HOME/wgetrc"; # NOTE: look in xdg-desktop.nix
      XCOMPOSECACHE = "$XDG_CONFIG_HOME/X11/xcompose";
      XCOMPOSEFILE = "$XDG_CONFIG_HOME/X11/xcompose";
      _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"; # FIXME: not working

      GRIM_DEFAULT_DIR = "$HOME/pictures/screenshoots"; # NOTE: look in home.nix > activation
      CC = "${pkgs.clang}/bin/clang";
      NIXOS_OZONE_WL = "1"; # hint electrons apps to use wayland
    };
  };
}
