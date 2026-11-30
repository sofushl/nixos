# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.keyring =
    {
      userconf,
      pkgs,
      lib,
      config,
      ...
    }:
    {
      services.gnome.gnome-keyring.enable = true;
      services.dbus.packages = [ pkgs.gnome-keyring ];

      environment.systemPackages = [
        pkgs.libsecret
        pkgs.seahorse
      ];

      security.pam.services = {
        login = {
          enableGnomeKeyring = true;
          fprintAuth = false;
        };
        greetd = {
          enableGnomeKeyring = true;
          fprintAuth = false;
        };
        hyprlock = {
          enable = true;
          enableGnomeKeyring = true;
          fprintAuth = false;
        };
      };

      security.polkit = {
        enable = true;
        enablePkexecWrapper = true;
      };

    };
}
