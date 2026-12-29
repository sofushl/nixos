# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, ... }:

{
  flake.nixosModules.disko =
    { userconf, lib, ... }:
    {

      imports = [ inputs.disko.nixosModules.disko ];

      boot.tmp.cleanOnBoot = true;

      services.btrfs.autoScrub = {
        enable = true;
        fileSystems = [
          "/nix"
          "/persistent"
        ]
        ++ lib.optional userconf.mounttmp "/tmp";
        interval = "monthly";
      };

      fileSystems."/nix".neededForBoot = true;
      fileSystems."/persistent".neededForBoot = true;
      systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

      disko.devices.nodev = {
        "/" = {
          fsType = "tmpfs";
          mountOptions = [
            "size=25%"
            "mode=755"
          ];
        };
      };

      disko.devices.disk.main = {
        device = "/dev/disk/by-id/${userconf.disk}";
        type = "disk";

        content.type = "gpt";

        content.partitions.boot = {
          name = "boot";
          size = "1M";
          type = "EF02";
        };

        content.partitions.esp = {
          priority = 1;
          name = "ESP";
          size = "300M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        content.partitions.root = {
          name = "root";
          size = "100%";

          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];

            subvolumes = lib.mkMerge [
              {
                "/persistent" = {
                  mountOptions = [
                    "subvol=persistent"
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/persistent";
                };

                "/nix" = {
                  mountOptions = [
                    "subvol=nix"
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/nix";
                };
              }

              (lib.mkIf userconf.mounttmp {
                "/tmp" = {
                  mountOptions = [
                    "subvol=tmp"
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/tmp";
                };
              })
            ];
          };
        };
      };
    };
}
