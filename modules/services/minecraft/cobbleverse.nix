# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.minecraftCobbleverse =
    {
      pkgs,
      lib,
      userconf,
      ...
    }:
    let
      serverName = "cobbleverse";
      mc = import ../../../lib/minecraft.nix { inherit pkgs; };

      mrpack = pkgs.fetchurl {
        name = "COBBLEVERSE-1.8.1.mrpack";
        url = "https://cdn.modrinth.com/data/Jkb29YJU/versions/3H4vNHWe/COBBLEVERSE%201.8.1.mrpack";
        hash = "sha512-DwpQg+2RYaoEvm77MpuON1xjFezBe4GXu5Iu7/KMqvFji0yucGanqkkEYSuYsrK7NypxZLQffcl7p2Fu9LHilQ==";
      };

      pack = pkgs.runCommand "cobbleverse-pack" { nativeBuildInputs = [ pkgs.unzip ]; } ''
        unzip -q ${mrpack} modrinth.index.json 'overrides/config/*' 'overrides/datapacks/*' 'overrides/mods/*' -d $out
      '';
      manifest = builtins.fromJSON (builtins.readFile "${pack}/modrinth.index.json");

      serverLibs = [
        "athena"
        "fusion"
      ];

      wanted =
        dir: f:
        lib.hasPrefix "${dir}/" f.path
        && (f.env.server != "unsupported" || lib.any (n: lib.hasPrefix "${dir}/${n}-" f.path) serverLibs);

      downloaded =
        dir:
        map (f: {
          name = baseNameOf f.path;
          path = pkgs.fetchurl {
            name = lib.strings.sanitizeDerivationName (baseNameOf f.path);
            url = builtins.head f.downloads;
            hash = builtins.convertHash {
              hash = f.hashes.sha512;
              hashAlgo = "sha512";
              toHashFormat = "sri";
            };
          };
        }) (builtins.filter (wanted dir) manifest.files);

      bundled =
        dir:
        lib.mapAttrsToList (name: _: {
          inherit name;
          path = "${pack}/overrides/${dir}/${name}";
        }) (builtins.readDir "${pack}/overrides/${dir}");

      mods = pkgs.linkFarm "cobbleverse-mods" (downloaded "mods" ++ bundled "mods");
      datapacks = pkgs.linkFarm "cobbleverse-datapacks" (downloaded "datapacks" ++ bundled "datapacks");

      initialPacks = [
        "vanilla"
        "fabric"
        "Terralith-DP.zip"
        "COBBLEVERSE-Hoenn-DP.zip"
        "COBBLEVERSE-Johto-DP.zip"
        "COBBLEVERSE-Sinnoh-DP.zip"
      ];
    in
    {
      services.minecraft-servers.servers.${serverName} = {
        enable = true;
        autoStart = true;
        package = pkgs.fabricServers.fabric-1_21_1;
        jvmOpts = mc.jvmOpts {
          heapGB = 8;
          kind = "modded";
        };

        serverProperties = {
          server-ip = "127.0.0.1";
          server-port = mc.ports.${serverName};

          difficulty = 2;
          gamemode = 0;
          max-players = 20;
          motd = "ABACORD COBBLEVERSE";

          white-list = true;
          enforce-whitelist = true;

          allow-flight = true;

          spawn-protection = 0;
          enable-command-block = true;

          simulation-distance = 8;
          view-distance = 12;

          enforce-secure-profile = false;
          sync-chunk-writes = false;

          initial-enabled-packs = lib.concatStringsSep "," initialPacks;
        };

        symlinks.mods = mods;
        files = {
          config = "${pack}/overrides/config";
          inherit datapacks;
        };
      };

      systemd.services."minecraft-server-${serverName}".serviceConfig = userconf.prioServiceConfig {
        memoryHighGB = 10;
        memoryMaxGB = 15;
      };
    };
}
