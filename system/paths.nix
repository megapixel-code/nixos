{
  lib,
  user,
  config,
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
  };
}
