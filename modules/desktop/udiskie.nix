# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.udiskie = {
    services.udiskie = {
      enable = true;
      automount = true;
      settings = {
        program_options = {
          udisks_version = 2;
        };
        icon_names.media = [ "media-optical" ];
      };
    };
  };
}
