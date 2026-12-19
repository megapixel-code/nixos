{
  lib,
  user,
  config,
  ...
}:
{
  options =
    let
      pathOpt = { ... }: {
        options = {
          target = lib.mkOption {
            type = lib.types.path;
            default = null;
          };
          origin = lib.mkOption {
            type = lib.types.path;
            default = null;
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
      my.paths = lib.mkOption {
        default = [ ];
        type = lib.types.listOf (lib.types.submodule pathOpt);
      };
    };

  config = {

    systemd.tmpfiles.rules = lib.concatLists (
      map (path_opt: [
        (lib.mkIf path_opt.create_parent_dir "d ${dirOf path_opt.target} 770 ${path_opt.user} ${path_opt.group} - -")
        "L+ ${path_opt.target} ${path_opt.permissions} ${path_opt.user} ${path_opt.group} - ${path_opt.origin}"
      ]) config.my.paths
    );
  };
}
