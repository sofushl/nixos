# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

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
      programs = {
        niri = {
          enable = true;
          package = pkgs.niri;
          useNautilus = true;
        };
        appimage = {
          enable = true;
          binfmt = true;
        };
      };

      services = {
        gnome.gnome-keyring.enable = true;
        udisks2.enable = true;
        greetd = {
          enable = true;
          settings = {
            initial_session = {
              command = "${pkgs.niri}/bin/niri-session";
              user = userconf.username;
            };
            default_session = {
              command = "${pkgs.niri}/bin/niri-session";
              user = userconf.username;
            };
          };
        };
      };

      environment.sessionVariables = {
        XCURSOR_THEME = "Bibata-Modern-Classic";
        XCURSOR_PATH = lib.mkForce "${pkgs.bibata-cursors}/share/icons";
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
