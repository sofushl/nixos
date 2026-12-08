# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, ... }:
{
  flake.nixosModules.imperative =
    {
      pkgs,
      userconf,
      ...
    }:

    {
      imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

      services.flatpak = {
        enable = true;
        remotes = [
          {
            name = "flathub";
            location = "https://flathub.org/repo/flathub.flatpakrepo";
          }
        ];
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
