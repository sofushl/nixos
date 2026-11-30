# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.regreet =
    {
      pkgs,
      config,
      userconf,
      lib,
      ...
    }:
    let
      c = userconf.theme;
    in
    {
      services.displayManager.regreet = {
        enable = true;
        package = pkgs.regreet;
        theme.name = "Adwaita-dark";

        font = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font Mono";
          size = 14;
        };

        cursorTheme = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
        };

        settings = {
          skip_selection = true;

          GTK = {
            application_prefer_dark_theme = true;
            cursor_blink = false;
          };

          appearance.greeting_msg = "Log in";

          widget.clock = {
            format = "%H:%M%n%A, %d %B";
            resolution = "1s";
            timezone = "Europe/Oslo";
          };
        };

        extraCss = ''
          @define-color accent_color ${c.primary};
          @define-color accent_bg_color ${c.primary};
          @define-color accent_fg_color ${c.text.selected};

          window {
            background-color: ${c.bg.primary};
            color: ${c.text.primary};
          }

          entry, passwordentry {
            background-color: ${c.bg.secondary};
            color: ${c.text.primary};

            border: 1px solid ${c.inactive};
            border-radius: 6px;

            padding: 8px;
            box-shadow: none;
          }

          entry:focus-within,
          passwordentry:focus-within {
            border-color: ${c.primary};
            box-shadow: none;
          }

          button {
            background-image: none;
            background-color: ${c.bg.secondary};
            color: ${c.text.primary};

            border: 1px solid ${c.inactive};
            border-radius: 6px;
            padding: 8px;
          }

          button:hover {
            border-color: ${c.primary};
          }

          button.suggested-action {
            background-color: ${c.primary};
            color: ${c.text.selected};
            border-color: ${c.primary};
          }

          selection {
            background-color: ${c.primary};
            color: ${c.text.selected};
          }
        '';
      };
    };
}
