{
  pkgs,
  user,
  ...
}:
{
  # portal config :
  xdg = {
    portal = {
      enable = true;
      xdgOpenUsePortal = true;

      wlr = {
        enable = true;
        settings = {
          screencast = {
            chooser_type = "simple";
            chooser_cmd = "${pkgs.slurp}/bin/slurp -f 'Monitor: %o' -or";
          };
        };
      };

      extraPortals = with pkgs; [
        xdg-desktop-portal
        xdg-desktop-portal-wlr
        xdg-desktop-portal-gtk
        xdg-desktop-portal-termfilechooser
      ];

      config = {
        # pattern :
        # {name} -> "{name}-" -> {name}-portals.conf file
        # common -> empty -> portals.conf file
        # located at /etc/xdg/xdg-desktop-portal/{name}-portals.conf
        mango = {
          default = [
            "gtk"
          ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
          "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
          "org.freedesktop.impl.portal.Inhibit" = [ "none" ];

          "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ]; # NOTE: config is located in xdg-desktop.nix
        };
      };
    };
  };

  my.symlinks = [
    {
      target = "/home/${user}/.config/xdg-desktop-portal-termfilechooser/config";
      origin = pkgs.writeText "config" ''
        [filechooser]
        cmd=${pkgs.xdg-desktop-portal-termfilechooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
        default_dir=$HOME/downloads
        create_help_file=1
        env=TERMCMD='kitty --title filechooser'
        env=PATH="$PATH:/run/current-system/sw/bin"
        open_mode=suggested
        save_mode=last
      '';
      user = user;
    }
  ];

  environment.sessionVariables = {
    GDK_DEBUG = "portals"; # for gtk apps
    GTK_USE_PORTAL = "1"; # for outdated gtk apps
    QT_QPA_PLATFORMTHEME = "xdgdesktopportal"; # for qt apps
  };
}
