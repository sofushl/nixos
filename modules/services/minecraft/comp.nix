# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.minecraftComp =
    {
      pkgs,
      lib,
      userconf,
      ...
    }:
    let
      serverName = "comp";
      mc = import ../../../lib/minecraft.nix { inherit pkgs; };

      inherit (import ../../../lib/pkgs.nix pkgs) achievementcomp bluemapPlugin;

      githubDatapacks = { inherit achievementcomp; };

      hocon = pkgs.formats.hocon { };
      bluemapMaps =
        lib.mapAttrs
          (_: dimension: {
            world = "/var/lib/minecraft/${serverName}/world";
            inherit dimension;
          })
          {
            overworld = "minecraft:overworld";
            nether = "minecraft:the_nether";
            end = "minecraft:the_end";
          };

      bluemapConf = {
        "plugins/BlueMap/core.conf" = hocon.generate "core.conf" { accept-download = true; };
        "plugins/BlueMap/webserver.conf" = hocon.generate "webserver.conf" {
          enabled = true;
          ip = "127.0.0.1";
          port = 8100;
        };
        "plugins/BlueMap/storages/file.conf" = hocon.generate "file.conf" {
          storage-type = "FILE";
          root = "bluemap/web/maps";
        };
      }
      // lib.mapAttrs' (
        n: v: lib.nameValuePair "plugins/BlueMap/maps/${n}.conf" (hocon.generate "${n}.conf" v)
      ) bluemapMaps;
    in
    {
      services.minecraft-servers.servers.${serverName} = {
        enable = true;
        autoStart = false;
        package = pkgs.purpur-server;
        jvmOpts = mc.jvmOpts {
          heapGB = 8;
          kind = "plugin";
        };

        serverProperties = {
          server-ip = "127.0.0.1";
          server-port = mc.ports.${serverName};

          level-seed = 7702654185421006115;
          difficulty = 3;
          gamemode = 2;
          max-players = 100;
          motd = "Abellan minecraft server";
          white-list = false;

          simulation-distance = 5;
          spawn-protection = 0;
          view-distance = 16;

          enforce-secure-profile = false;

          player-idle-timeout = 0;
          entity-broadcast-range-percentage = 100;
          sync-chunk-writes = false;
        };

        symlinks =
          lib.mapAttrs' (n: v: lib.nameValuePair "world/datapacks/${n}" v) githubDatapacks
          // bluemapConf
          // {
            "plugins/BlueMap.jar" = bluemapPlugin;
          };
      };

      services.nginx.virtualHosts.${userconf.abelDom} = {
        forceSSL = true;
        useACMEHost = userconf.homeDom;
        locations."/".proxyPass = "http://127.0.0.1:8100";
      };

      systemd.services."minecraft-server-${serverName}".serviceConfig = userconf.prioServiceConfig {
        memoryHighGB = 10;
        memoryMaxGB = 15;
      };
    };
}
