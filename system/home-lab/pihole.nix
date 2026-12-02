{
  lib,
  config,
  pkgs-stable,
  my_lib,
  ...
}:
let
  service = "pihole";
  home-lab = config.my.home-lab;
  cfg = home-lab.${service};

  dnsproxy_port = 5053;

  # NOTE: https://sebsauvage.net/wiki/doku.php?id=dns-alternatifs
  dns_services = {
    FDN = {
      website = "https://www.fdn.fr/actions/dns/";
      dns = [
        "80.67.169.12"
        "80.67.169.40"
      ];
      DoH = [
        "https://ns0.fdn.fr/dns-query"
        "https://ns1.fdn.fr/dns-query"
      ];
    };
    DNSforge = {
      website = "https://dnsforge.de/#dnsdaten";
      dns = [
        "138.199.149.249"
        "78.47.71.194"
      ];
      DoH = [
        "https://blank.dnsforge.de/dns-query"
      ];
    };
    LibreDNS = {
      website = "https://libreops.cc/";
      dns = [
        "88.198.92.222"
        "192.71.166.92"
      ];
      DoH = [
        "https://doh.libredns.gr/dns-query"
      ];
    };
    bortzmeyer = {
      website = "bortzmeyer.fr";
      DoH = [ "https://doh.bortzmeyer.fr" ];
    };
    shaftInc = {
      website = "ShaftInc.fr";
      DoH = [
        "https://dns.shaftinc.fr/"
      ];
    };
  };
  all_dns_services = lib.attrValues dns_services;
  dns_get =
    type:
    builtins.concatLists (
      map (service: if (service ? "${type}") then service."${type}" else [ ]) all_dns_services
    );
  dns_ips = dns_get "dns";
  dns_DoH = dns_get "DoH";
in
{
  options = my_lib.makeServiceOption service;

  config = lib.mkIf cfg.enable {
    my.home-lab.${service} = {
      port = 3000;
      host = "127.0.0.1";
    };

    services.pihole-web = {
      enable = true;
      package = pkgs-stable.pihole-web;
      ports = [ (lib.toString cfg.port) ];
      hostName = "${cfg.prefix}.${home-lab.baseDomain}";
    };

    services.pihole-ftl = {
      enable = true;
      package = pkgs-stable.pihole-ftl;
      piholePackage = pkgs-stable.pihole;
      openFirewallDNS = true;

      settings = {
        dns = {
          upstreams = [
            "127.0.0.1#${lib.toString dnsproxy_port}"
          ];
          piholePTR = "HOSTNAME";
          hosts =
            let
              home-lab_sub_attrs = builtins.filter (value: if value ? enable then value.enable else false) (
                builtins.attrValues config.my.home-lab
              );
              all_prefixes = lib.concatLists (
                map (sub_attrs: if (sub_attrs ? prefix) then [ sub_attrs.prefix ] else [ ]) home-lab_sub_attrs
              );
            in
            [
              "${config.my.networking.router.ip} router"
              "${config.my.networking.server.ip} server"
              "${config.my.networking.server.ip} ${home-lab.baseDomain}"
            ]
            ++ lib.concatLists (
              map (prefix: [
                "${config.my.networking.server.ip} ${prefix}.${home-lab.baseDomain}"
              ]) all_prefixes
            );

          listeningMode = "ALL";
          optimizer = 43200; # 12h
        };
        webserver.api.excludeDomains = [
          # TODO: block all non-A request for baseDomain.
          # not working, log files for flt shows no regex got compiled
          # https://docs.pi-hole.net/regex/
          # https://docs.pi-hole.net/regex/pi-hole/
        ];
      };

      lists =
        let
          blocked_lists = [
            "https://ublockorigin.github.io/uAssets/filters/privacy.min.txt"
            "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/tif.txt"
            "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.plus.txt"
            "http://sbc.io/hosts/hosts"
            "https://big.oisd.nl/"
            "https://hostfiles.frogeye.fr/firstparty-trackers-hosts.txt"
          ];
        in
        lib.map (list: {
          enabled = true;
          url = list;
          type = "block";
        }) blocked_lists;
    };

    services.dnsproxy = {
      enable = true;
      package = pkgs-stable.dnsproxy;
      settings = {
        cache-size = 0;
        listen-addresses = [ "127.0.0.1" ];
        listen-ports = [ dnsproxy_port ];

        bootstrap = map (ip: "${ip}:53") dns_ips;
        upstream = dns_DoH;
      };
    };
  };
}
