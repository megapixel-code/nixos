{
  lib,
  pkgs,
  user,
  config,
  import-tree,
  ...
}:
{
  options =
    let
      opts = { ... }: {
        options = {
          target = lib.mkOption {
            type = lib.types.path;
            default = null;
          };
          origin = lib.mkOption {
            type = lib.types.path;
            default = null;
          };
          force = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "will remove and replace the file/folder if the it does not match the rule";
          };
          create_parent_dir = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          user = lib.mkOption {
            type = lib.types.str;
            default = user;
          };
          group = lib.mkOption {
            type = lib.types.str;
            default = "root";
          };
          permissions = lib.mkOption {
            type = lib.types.str;
            default = "700";
          };
        };
      };
    in
    {
      my.symlinks = lib.mkOption {
        default = [ ];
        type = lib.types.listOf (lib.types.submodule opts);
      };
    };

  config = {
    # NOTE: use "journalctl -u systemd-tmpfiles-resetup.service"
    systemd.tmpfiles.settings =
      let
        one_symlink = opts: num: {
          "${toString num}-paths" = lib.mkMerge [
            (lib.mkIf opts.create_parent_dir {
              ${dirOf opts.target}."d${lib.optionalString opts.force "="}" = {
                user = opts.user;
                group = opts.group;
                mode = "770";
              };
            })
            {
              ${opts.target}."L+${lib.optionalString opts.force "="}" = {
                user = opts.user;
                group = opts.group;
                mode = opts.permissions;
                argument = toString opts.origin;
              };
            }
          ];
        };
        numbers = (lib.imap0 (i: v: i) config.my.symlinks);
      in
      lib.mkMerge (map (n: one_symlink (builtins.elemAt config.my.symlinks n) n) numbers);

    # TODO: is it in the right file ?
    systemd.user.services."symlink_dotfiles" =
      let
        dotfiles_path = ../dotfiles;

        depth = path: builtins.length (lib.lists.flatten (builtins.split "/" (toString path))) - 1;
        relative_depth = me: other: (depth me) - (depth other);

        all_paths = import-tree (i: i.leaves) (i: i.initFilter (x: true)) dotfiles_path;
        all_unique_dirs = lib.unique (map (path: dirOf path) all_paths);
        all_dotfiles_paths = lib.filter (path: (relative_depth path dotfiles_path) == 1) all_unique_dirs;
      in
      {
        enable = true;
        # TODO: find a way to run it only on script change (right now it restart at every rebuild)
        #       see NOTE bellow
        # TODO: maybe do the same to check if files in desktop_dir changed
        wantedBy = [ "nixos-activation.service" ];
        restartTriggers = [ "nixos-activation.service" ];
        serviceConfig = {
          ExecStart =
            let
              paths = config.my.paths;
              symlink = pkgs.writeShellApplication {
                name = "symlink";
                runtimeInputs = with pkgs; [ stow ];
                # NOTE: having dotfile_path being computed is important to update
                #       every time we change files in dotfiles
                text = ''
                  # will update the following dotfile paths:
                  ${lib.concatStringsSep "\n" (
                    map (dotfile_path: "# ${baseNameOf dotfile_path} -> ${dotfile_path}") all_dotfiles_paths
                  )}

                  config_dir="${paths.xdg.config_home}"
                  desktop_dir="${paths.xdg.data_home}/applications"

                  mkdir -p "$config_dir" "$desktop_dir"

                  stow --dir="${paths.nixos_config_dir}" --target="$config_dir" -S dotfiles

                  rm -f "$desktop_dir"/*.desktop
                  ln -sfn ${paths.home}/desktop/*.desktop "$desktop_dir"
                '';
              };
            in
            lib.getExe symlink;
          Type = "oneshot";
        };
      };
  };
}
