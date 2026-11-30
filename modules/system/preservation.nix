# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, ... }:
{
  flake.nixosModules.preservation =
    {
      userconf,
      config,
      lib,
      ...
    }:
    {

      imports = [ inputs.preservation.nixosModules.default ];

      preservation.enable = true;

      zramSwap = {
        enable = true;
        algorithm = "zstd";
        memoryPercent = 25;
        priority = 10;
      };

      swapDevices = [
        {
          device = "/persistent/swapfile";
          size = 4096;
          priority = 1;
        }
      ];

      preservation.preserveAt."/persistent" = {
        directories = [
          {
            directory = "/var/lib";
            inInitrd = true;
          }
          "/etc/ssh"
          "/etc/nixos"
          "/opt"
        ]
        ++ lib.optional config.networking.networkmanager.enable "/etc/NetworkManager"
        ++ lib.optional userconf.bisync userconf.cloud;

        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
          }
        ];

        users.${userconf.username} = {
          directories = [ ".ssh" ];
          files = [ ".bash_history" ];
        };
      };
    };
}
