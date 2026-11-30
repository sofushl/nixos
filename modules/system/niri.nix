# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ self, ... }:

# REQUIRES HOME AND NIXOS IMPORT "niri"

{
  flake.nixosModules.niri =
    {
      pkgs,
      inputs,
      userconf,
      lib,
      ...
    }:
    {
      programs.niri = {
        enable = true;
        package = pkgs.niri;
        useNautilus = true;
      };

      imports = with self.nixosModules; [ regreet ];

      services = {
        gnome.gnome-keyring.enable = true;
        udisks2.enable = true;
      };

      xdg.icons.fallbackCursorThemes = [ "Bibata-Modern-Classic" ];

      preservation.preserveAt."/persistent" = {
        users.${userconf.username} = {
          directories = [
            "Downloads"

            ".local/share/keyrings"
            ".local/state/wireplumber"

            ".librewolf"
            ".config/vesktop/sessionData/"
            ".config/Element"
            ".config/spotify"
            ".cache/spotify"
          ];
        };
      };
    };
}
