{
  pkgs,
  user,
  lib,
  config,
  hostName,
  ...
}:
{
  options = {
    nvim.extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
    };
  };

  config = lib.mkIf config.home-manager.users.${user}.my.pkgs.utilities.system.enable {
    environment.systemPackages =
      let
        extraWrapperArgs = [
          "--suffix"
          "PATH"
          ":"
          (lib.makeBinPath config.nvim.extraPackages)
        ];
      in
      [
        (pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
          wrapperArgs = extraWrapperArgs;
          wrapRc = false;
        })
      ];

    nvim.extraPackages = with pkgs; [
      git
      gnumake
      cmake
      gcc
      curl
      busybox
      wl-clipboard
      fzf
      universal-ctags

      # language servers
      lua-language-server # lua
      pyrefly # python
      bash-language-server # bash
      metals # scala
      nil # nix
      nixd # nix

      tinymist # typst
      neocmakelsp # cmake
      superhtml # html
      vscode-css-languageserver # css
      vscode-json-languageserver # json/jsonc
      yaml-language-server # yaml
      tombi # toml lsp/formatter/linter

      # formatters
      shfmt # bash
      prettierd # css, and more but just css for now
      typstyle # typst
      nixfmt # nix
      mbake # make
      shellcheck # bash

      # DAP
      vscode-extensions.vscjava.vscode-java-debug
      vscode-extensions.vscjava.vscode-java-test

      # plugins
      nodejs # Markdown Preview
      yarn # Markdown Preview
      typst # preview and compile
      tree-sitter # tree-sitter
      rustc # parinfer
    ];

    environment.sessionVariables = {
      WAKATIME_HOME = "$XDG_DATA_HOME/wakatime";
    };

    systemd.tmpfiles.rules =
      let
        # TODO: stop using home-manager, migrate to using this:
        # maybe create lib function for this / or option
        target = "/home/${user}/.local/share/wakatime/.wakatime.cfg"; # TODO: use xdg variables
        origin = (
          pkgs.writeText ".wakatime.cfg" ''
            [settings]
            debug = false
            api_url = https://${config.my.services.wakapi.prefix}.${config.my.home_lab.baseDomain}/api
            api_key = 9ca6f6c0-ed2b-40e1-91cb-30c108e3d727
            hide_file_names = false
            hide_project_names = false
            hide_branch_names = false
            hide_dependencies = false
            hide_project_folder = false
            offline = true
            hostname = ${hostName}
          ''
        );
      in
      [
        "d ${dirOf target} 770 ${user} wheel - -"
        "L+ ${target} 770 ${user} wheel - ${origin}"
      ];
  };
}
