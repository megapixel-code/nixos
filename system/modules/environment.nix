{
  pkgs,
  config,
  ...
}:
{
  environment = {
    shellAliases = {
      l = null;
      ls = null;
      ll = null;
    };

    sessionVariables =
      let
        paths = config.my.paths;
      in
      {
        NIXOS_CONFIG_DIR = "${paths.nixos_config_dir}";
        GRIM_DEFAULT_DIR = "${paths.xdg.pictures_dir}/screenshoots"; # NOTE: look in home.nix > activation

        CC = "${pkgs.clang}/bin/clang";
        NIXOS_OZONE_WL = "1"; # hint electrons apps to use wayland
      };
  };
}
