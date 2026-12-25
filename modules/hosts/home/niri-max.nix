# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ self, ... }: {
  flake.homeModules.niriMax = { pkgs, ... }: {
    imports = with self.homeModules; [
      niriMin
      obsidian
      vscodium
      bun
      docker
      python
    ];

    home.packages = with pkgs; [
      libreoffice
      wl-clicker
      postman
      krita
      inkscape
      blender
      freecad
    ];
  };
}
