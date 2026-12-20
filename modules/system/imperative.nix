# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.imperative =
    {
      pkgs,
      userconf,
      ...
    }:

    {
      services.flatpak = {
        enable = true;
        package = pkgs.flatpak;
      };

      programs.appimage = {
        enable = true;
        binfmt = true;
      };

      environment.systemPackages = with pkgs; [
        wineWow64Packages.stable
        winetricks
        cabextract
      ];

      preservation.preserveAt."/persistent".users.${userconf.username} = {
        directories = [
          ".local/share/flatpak"
          ".var"

          ".local/bin"
          ".local/opt"

          ".local/share/appimages"
          ".local/share/applications"
          ".local/share/icons"

          ".wine"
          ".local/share/wineprefixes"
          ".cache/winetricks"
        ];
      };
    };
}
