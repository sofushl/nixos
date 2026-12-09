# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, ... }:
{
  flake.nixosModules.nix = {
    nix = {
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];

        download-speed = 2048;
        http-connections = 4;
        max-substitution-jobs = 4;
        max-jobs = 2;

        fallback = true;
        warn-dirty = false;
        log-lines = 30;
        min-free = 5 * 1024 * 1024 * 1024;
        max-free = 20 * 1024 * 1024 * 1024;
      };

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
        persistent = true;
        randomizedDelaySec = "45min";
      };

      optimise = {
        automatic = true;
        dates = [ "weekly" ];
      };

      daemonCPUSchedPolicy = "idle";
      daemonIOSchedClass = "idle";

      channel.enable = false;
      nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
      registry.nixpkgs.flake = inputs.nixpkgs;
    };
  };
}
