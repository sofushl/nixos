# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

# REQUIRES HOME AND NIXOS IMPORT "base"
{
  flake.nixosModules.base =

    {
      pkgs,
      config,
      userconf,
      lib,
      ...
    }:

    {
      # Set locales to Norwegian, but with English language
      time.timeZone = "Europe/Oslo";
      i18n.defaultLocale = "nb_NO.UTF-8";
      i18n.extraLocaleSettings.LANG = "en_GB.UTF-8";
      console.useXkbConfig = true;

      users.users.root.hashedPasswordFile = "/var/lib/secrets/${userconf.username}.hash";
      security.sudo.wheelNeedsPassword = true;

      system.activationScripts.pinfile.text = ''
        install -d -m 0700 -o root -g root /var/lib/secrets
        if [ ! -s /var/lib/secrets/${userconf.username}.hash ]; then
          umask 077
          ${pkgs.mkpasswd}/bin/mkpasswd -m yescrypt p > /var/lib/secrets/${userconf.username}.hash
          chmod 0400 /var/lib/secrets/${userconf.username}.hash
        fi
      '';

      system.activationScripts.users.deps = [ "pinfile" ];

      boot.kernelPackages = pkgs.linuxPackages_latest;

      networking = {
        hostName = userconf.host;
        nftables.enable = true;
        firewall = {
          enable = true;
          rejectPackets = false;
          logRefusedConnections = false;
          logRefusedPackets = false;
        };
      };
      system.stateVersion = userconf.state;

      nix = {
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          sandbox = true;
          auto-optimise-store = true;
        };
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
        };
        optimise = {
          automatic = true;
          dates = [ "weekly" ];
        };
      };

      services = {
        xserver = {
          xkb = {
            layout = "no";
            variant = "nodeadkeys";
          };
        };

        logind.settings.Login = {
          HandlePowerKey = "ignore";
          HandlePowerKeyLongPress = "poweroff";
        };

        thermald.enable = true;

        fstrim = {
          enable = true;
          interval = "weekly";
        };

        smartd = {
          enable = true;
          autodetect = true;
        };

        fwupd.enable = true;

        journald.settings.Journal.SystemMaxUse = "500M";
      };

      programs = {
        neovim = {
          enable = true;
          defaultEditor = true;
          viAlias = true;
          vimAlias = true;
        };

        git = {
          enable = true;

          config = {
            user = {
              name = userconf.displayname;
              email = userconf.email;
            };

            init.defaultBranch = "main";
            core.editor = "nvim";
          };
        };
      };
    };

  flake.homeModules.base =

    {
      pkgs,
      config,
      userconf,
      lib,
      ...
    }:
    {
      programs.home-manager = {
        enable = true;
      };

      targets.genericLinux = {
        enable = true;
        gpu.enable = true;
        nixGL.vulkan.enable = true;
      };

      home.stateVersion = userconf.state;
    };
}
