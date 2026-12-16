{
  lib,
  config,
  my_lib,
  ...
}:
let
  service = "torrent_stack";
  container_name = "torrent";
  services = config.my.services;
  cfg = services.${service};
  networking = config.my.networking;

  i2p_httpproxy_available = true;

  services_ports = {
    i2p = 7070;
    torrent = 8080;
  };
in
{
  options =
    lib.recursiveUpdate
      {
        my.services.${service}.enable = lib.mkEnableOption "enable torrent stack";
      }
      (
        builtins.foldl' (acc: elem: lib.recursiveUpdate acc elem) {
        } (map (service: my_lib.makeServiceOption service) (lib.attrNames services_ports))
      );

  config = lib.mkIf cfg.enable {
    my.services = lib.mapAttrs (name: port: {
      enable = true;
      auto-proxy = true;
      prefix = "${name}";
      category = "torrent";
      port = port;
      host = "192.168.100.2";
    }) services_ports;

    networking = {
      nat = {
        internalInterfaces = [ "ve-${container_name}" ];
      };
    };

    containers.${container_name} = {
      autoStart = true;
      privateNetwork = true;
      hostAddress = "192.168.100.1";
      localAddress = "192.168.100.2";

      bindMounts = lib.mkMerge (
        lib.map
          (folder: {
            "${folder}".isReadOnly = false;
          })
          [
            services.paths.movies.path
            services.paths.series.path
            services.paths.downloads.path
          ]
      );

      forwardPorts = [
        {
          containerPort = networking.i2p.port;
          hostPort = networking.i2p.port;
          protocol = "tcp";
        }
        {
          containerPort = networking.i2p.port;
          hostPort = networking.i2p.port;
          protocol = "udp";
        }
      ];

      config =
        {
          lib,
          ...
        }:
        let
          i2p_sam_port = 7656;
          i2p_httpproxy_port = 4444;
        in
        {
          networking = {
            useHostResolvConf = true;
            usePredictableInterfaceNames = true;

            firewall = {
              enable = true;
              allowedTCPPorts = [
                services_ports.torrent
                services_ports.i2p
                networking.i2p.port
                (lib.mkIf i2p_httpproxy_available i2p_httpproxy_port)
              ];
              allowedUDPPorts = [
                networking.i2p.port
                (lib.mkIf i2p_httpproxy_available i2p_httpproxy_port)
              ];
            };

            proxy.default = "http://127.0.0.1:${lib.toString i2p_httpproxy_port}";
          };

          users.groups = {
            data = {
              name = "data";
              gid = 6969;
            };
          };

          services = lib.mkMerge [
            {
              i2pd = {
                enable = true;
                settings = {
                  port = networking.i2p.port;

                  http = {
                    strictheaders = false;
                    port = services_ports.i2p;
                    address = "0.0.0.0"; # webinterface available outside container
                  };
                  httpproxy = {
                    port = i2p_httpproxy_port;
                    address = lib.mkIf i2p_httpproxy_available "0.0.0.0";
                  };
                  sam = {
                    enabled = true;
                    address = "127.0.0.1";
                    port = i2p_sam_port;
                  };
                };
              };
            }

            {
              qbittorrent = {
                enable = true;

                webuiPort = services_ports.torrent;
                group = "data";

                serverConfig = {
                  LegalNotice.Accepted = true;

                  BitTorrent = {
                    Session = {
                      AddTrackersFromURLEnabled = true;
                      AdditionalTrackersURL = "https://cdn.jsdelivr.net/gh/ngosang/trackerslist@master/trackers_all_i2p.txt";
                      AnnounceToAllTrackers = true;
                      I2P = {
                        Enabled = true;
                        MixedMode = false;
                        PeXEnabled = true;
                        Port = i2p_sam_port;
                        Host = "127.0.0.1";
                      };
                      DefaultSavePath = services.paths.downloads.path;
                      TempPathEnabled = true;
                      DisableAutoTMMByDefault = false;
                      DisableAutoTMMTriggers = {
                        CategorySavePathChanged = false;
                        DefaultSavePathChanged = false;
                      };
                      MaxActiveTorrents = 1000;
                      MaxActiveDownloads = 5;
                      MaxActiveUploads = 1000;
                      MaxUploads = 50;
                      MaxUploadsPerTorrent = 5;
                      SeedChokingAlgorithm = "AntiLeech";
                      Interface = "lo";
                      InterfaceAddress = "127.0.0.1";
                      ProxyPeerConnections = true;
                      AnonymousModeEnabled = true;
                      Encryption = 0;
                    };
                  };

                  Meta = {
                    MigrationVersion = 8; # NOTE: needed otherwise options disappear
                  };

                  Network = {
                    Proxy = {
                      Type = "HTTP";
                      IP = "127.0.0.1";
                      Port = i2p_httpproxy_port;
                      AuthEnabled = false;
                      HostnameLookupEnabled = true;
                      Profiles = {
                        BitTorrent = true;
                        RSS = true;
                      };
                    };
                  };

                  Preferences = {
                    General.Locale = "en";
                    WebUI = {
                      Username = "ivan";
                      Password_PBKDF2 = "rkz3LkSVdSmb2GY/5+E2pA==:gZHm+ZlvcaU9LqDjYk6sYiegym0qtwcIpDGKvhMcl1Xkx5QiOfhY8woKrbpyeL25RDNt3McdyvNm7Ggd4oR1Nw==";
                    };
                  };

                  RSS = {
                    Session.EnableProcessing = true;
                  };
                };
              };
            }
          ];

          system.stateVersion = "25.05";
        };
    };
  };
}
