{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "searxng";
  cfg = config.my.services.${service};
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.services.${service} = {
      host = "127.0.0.1";
      port = 8888;
    };

    sops.secrets."searxng/key" = { };
    services.searx = {
      enable = true;
      package = pkgs-stable.searxng;
      redisCreateLocally = true;

      configureUwsgi = true;
      uwsgiConfig = {
        http = ":${lib.toString config.my.services.searxng.port}";
        socket = "/run/searx/searx.sock";
        chmod-socket = "660";
      };

      settings = {
        general = {
          debug = false;
          donation_url = false;
          contact_url = false;
          privacypolicy_url = false;
          enable_metrics = false;
        };

        ui = {
          theme_args.simple_style = "auto";
          default_locale = "en";
        };

        search = {
          safe_search = 0;
          autocomplete = "duckduckgo";
        };

        server = {
          bind_address = config.my.services.searxng.host;
          port = config.my.services.searxng.port;
          secret_key = config.sops.secrets."searxng/key".path;
        };

        engines = lib.mapAttrsToList (name: value: { inherit name; } // value) {
          "brave".disabled = true;
          # "duckduckgo".weight = 0.5;
          # "duckduckgo".weight = 2;
        };

        enabled_plugins = [
          "Basic Calculator"
        ];
      };
    };
  };
}
