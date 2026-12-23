# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# github search : "$thing language:nix"

{
  pkgs,
  lib,
  config,
  user,
  import-tree,
  ...
}:

{
  imports = [
    ./secrets.nix
    ./symlinks.nix
    (import-tree ./services)
    (import-tree ./modules)
    (import-tree ./programs)
  ];

  config = lib.mkMerge [
    (lib.mkIf config.home-manager.users.${user}.my.module_bluetooth.enable {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings = {
          General = {
            # Shows battery charge of connected devices on supported
            # Bluetooth adapters. Defaults to 'false'.
            Experimental = true;
          };
          Policy = {
            # Enable all controllers when they are found. This includes
            # adapters present on start as well as adapters that are plugged
            # in later on. Defaults to 'true'.
            AutoEnable = true;
          };
        };
      };
    })

    (lib.mkIf config.home-manager.users.${user}.my.module_audio.enable {
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };
    })

    (lib.mkIf config.home-manager.users.${user}.my.module_printing.enable {
      services = {
        printing = {
          enable = true;
          drivers = with pkgs; [
            gutenprint
            hplip
          ];
        };
        avahi = {
          enable = true;
          nssmdns4 = true;
          openFirewall = true;
        };
      };
    })

    (lib.mkIf config.home-manager.users.${user}.my.module_mango.enable {
      # Display manager :
      services = {
        displayManager.regreet.enable = true;
        greetd = {
          enable = true;
          settings = {
            default_session = {
              command = "mango";
              user = "${user}"; # autologin
            };
          };
        };
      };
    })

    (lib.mkIf config.home-manager.users.${user}.my.module_powersave.enable {
      powerManagement.enable = true;

      services.udev.extraRules =
        let
          mkRule =
            device_mask:
            lib.concatStringsSep ", " [
              ''ACTION=="add|change"''
              ''SUBSYSTEM=="block"''
              ''KERNEL=="${device_mask}"''
              ''ATTR{queue/rotational}=="1"''
              ''RUN+="${pkgs.hdparm}/bin/hdparm -B 90 -S 41 /dev/%k"''
            ];
          masks = config.home-manager.users.${user}.my.module_powersave.hard_drives;
        in
        lib.mkIf (masks != null) (lib.concatStringsSep "\n" (lib.map (mask: mkRule mask) masks));

      hardware = {
        # When enabled other devices can connect faster to us, however
        # the tradeoff is increased power consumption.
        bluetooth.settings.General.FastConnectable = true;

        nvidia.powerManagement = {
          enable = config.home-manager.users.${user}.my.module_powersave.gpu_type == "nvidia";
        };
      };

      services.upower.enable = true; # abstraction to get battery infos for external apps
      services.thermald.enable =
        config.home-manager.users.${user}.my.module_powersave.cpu_type == "intel"; # prevents overheating on Intel CPUs
      services.auto-cpufreq.enable = true;
    })

    (lib.mkIf config.home-manager.users.${user}.my.module_auto_upgrade.enable {
      system.autoUpgrade = {
        enable = true;
        flake = "github:megapixel-code/nixos";
        upgrade = false; # disable because useless since we are using a flake
        dates = "04:00";
        allowReboot = true;
        randomizedDelaySec = "30m";
      };
    })

    {
      # TODO: try sum like config.my = config.my // config.homemanager...user.my (merging attrs)

      documentation.dev.enable = true;

      boot.loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 20;
        };
        efi.canTouchEfiVariables = true;
      };

      nix = {
        package = pkgs.lixPackageSets.stable.lix;

        optimise.automatic = true;
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 30d";
        };

        settings = {
          trusted-users = [ "${user}" ];
          allowed-users = [ "${user}" ];

          abort-on-warn = true;

          experimental-features = [
            "nix-command"
            "flakes"
          ];
        };
      };

      time.timeZone = "Europe/Paris";

      # Select internationalisation properties.
      # Locales
      i18n = {
        defaultLocale = "en_US.UTF-8";
      };
      # console = {
      #   font = "Lat2-Terminus16"; TODO: find better font
      # };

      # enable the service to allow mounting filesystems
      services.udisks2.enable = true;
      services.gvfs.enable = true;

      users.users.${user} = {
        isNormalUser = true;
        extraGroups = [
          "wheel" # Administration group
        ];
      };

      # This option defines the first version of NixOS you have installed on this particular machine,
      # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
      #
      # Most users should NEVER change this value after the initial install, for any reason,
      # even if you've upgraded your system to a new NixOS release.
      #
      # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
      # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
      # to actually do that.
      #
      # This value being lower than the current NixOS release does NOT mean your system is
      # out of date, out of support, or vulnerable.
      #
      # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
      # and migrated your data accordingly.
      #
      # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
      system.stateVersion = "25.05"; # Did you read the comment?
    }
  ];
}
