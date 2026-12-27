{
  config,
  user,
  pkgs,
  lib,
  ...
}:
{
  config = lib.mkIf config.home-manager.users.${user}.my.pkgs.apps.enable {
    environment = {
      sessionVariables = {
        MOZ_ENABLE_WAYLAND = "1"; # tell mozilla you are on wayland
      };
      variables = {
        BROWSER = "librewolf";
      };
    };

    programs.firefox = {
      enable = true;
      package = pkgs.librewolf;

      preferencesStatus = "locked"; # reset preferences on each startup

      # https://discourse.nixos.org/t/declare-firefox-extensions-and-settings/36265
      # ---- POLICIES ----
      # Check about:policies#documentation for options.
      policies = {
        DefaultDownloadDirectory = "\${home}/downloads/"; # Set the default download directory
        DownloadDirectory = "\${home}/downloads/"; # Set and lock the download directory
        SearchEngines = {
          Default = "SearXNG";
          PreventInstalls = true;
          Add = [
            {
              Name = "SearXNG";
              URLTemplate = "https://search.ivanchtp.duckdns.org/search?q={searchTerms}";
              Method = "GET";
            }
            {
              Name = "DuckDuckGo";
              URLTemplate = "https://noai.duckduckgo.com/?q={searchTerms}";
              Method = "GET";
              Alias = "!ddg";
            }
            {
              Name = "Nix_Packages";
              URLTemplate = "https://search.nixos.org/packages?channel=unstable&query={searchTerms}";
              Method = "GET";
              IconURL = "https://search.nixos.org/images/nixos-logomark-default-gradient-none.svg";
              Alias = "!np";
            }
            {
              Name = "Nix_Options";
              URLTemplate = "https://search.nixos.org/options?channel=unstable&query={searchTerms}";
              Method = "GET";
              IconURL = "https://search.nixos.org/images/nixos-logomark-default-gradient-none.svg";
              Alias = "!no";
            }
            {
              Name = "Nix_Functions";
              URLTemplate = "https://noogle.dev/q/?term={searchTerms}";
              Method = "GET";
              IconURL = "https://search.nixos.org/images/nixos-logomark-default-gradient-none.svg";
              Alias = "!nf";
            }
            {
              Name = "Nix_Wiki";
              URLTemplate = "https://wiki.nixos.org/w/index.php?search={searchTerms}";
              Method = "GET";
              IconURL = "https://search.nixos.org/images/nixos-logomark-default-gradient-none.svg";
              Alias = "!nw";
            }
            {
              Name = "Wikipedia";
              URLTemplate = "https://en.wikipedia.org/w/index.php?search={searchTerms}";
              Method = "GET";
              IconURL = "https://en.wikipedia.org/static/favicon/wikipedia.ico";
              Alias = "!w";
            }
            {
              Name = "Youtube";
              URLTemplate = "https://www.youtube.com/results?search_query={searchTerms}";
              Method = "GET";
              IconURL = "https://www.youtube.com/s/desktop/adccb25c/img/favicon.ico";
              Alias = "!y";
            }
          ];
          Remove = [
            "DuckDuckGo No-AI"
            "Bing"
            "Google"
            "Perplexity"
            "Qwant"
            "Startpage"
            "Wikipedia (en)"
            "Mojeek"
          ];
        };
        SanitizeOnShutdown = {
          Cache = true;
          Cookies = true;
          FormData = true;
          Sessions = true;
          SiteSettings = true;
          Exceptions = [
            "https://ivanchtp.duckdns.org/"
            "https://wikipedia.org"
            "https://nixos.org"
            "https://www.youtube.com"
            "https://www.netflix.com"
            "https://www.deezer.com"
            "https://github.com"
            "https://discord.com"
            "https://whatsapp.com"
          ];
          Locked = true; # prevents user from changing manualy
        };

        # ---- EXTENSIONS ----
        # Check about:support for extension/add-on ID strings.
        # Valid strings for installation_mode are "allowed", "blocked",
        # "force_installed" and "normal_installed".
        ExtensionSettings =
          let
            moz = short: "https://addons.mozilla.org/firefox/downloads/latest/${short}/latest.xpi";
            all_extentsions = {
              "{3b84c123-55bd-4a5f-b681-75c40be99dbc}" = "windows-95-browser";
              "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "bitwarden-password-manager";
              "uBlock0@raymondhill.net" = "ublock-origin";
              "CanvasBlocker@kkapsner.de" = "canvasblocker";
              "sponsorBlocker@ajay.app" = "sponsorblock";
              "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" = "return-youtube-dislikes";
              "myallychou@gmail.com" = "youtube-recommended-videos";
              "tridactyl.vim@cmcaine.co.uk" = "tridactyl-vim";
            };
          in
          {
            "*".installation_mode = "blocked"; # blocks all addons except the ones specified below
          }
          // lib.mapAttrs (_: url: {
            install_url = moz url;
            installation_mode = "force_installed";
          }) all_extentsions;
      };

      # ---- PREFERENCES ----
      # Check about:config for options.
      preferences = {
        "widget.use-xdg-desktop-portal.file-picker" = 1;
        "browser.search.suggest.enabled" = true;
        "browser.startup.page" = 3; # auto restore previous windows and tabs
      };

      # find syntax examples : find / -type f -name "mozilla.cfg"
      autoConfig = ''
        // middle mouse scroll "autoscroll"
        pref("middlemouse.paste", false);
        pref("general.autoScroll", true);

        // keep resistFingerprinting while having darkmode work
        pref("privacy.resistFingerprinting", false);
        pref("privacy.fingerprintingProtection", true);
        pref(
          "privacy.fingerprintingProtection.overrides",
          "+AllTargets,-CSSPrefersColorScheme"
        );

        // change startup homepage
        lockPref("browser.startup.homepage", "about:blank");
      '';
    };

    environment.etc."firefox/policies/policies.json".target = "librewolf/policies/policies.json";
  };
}
