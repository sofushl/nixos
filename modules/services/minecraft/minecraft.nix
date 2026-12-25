# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ self, inputs, ... }:
{

  # REQUIRES PRESERVATION OF "/var/lib/minecraft/"

  flake.nixosModules.minecraft =
    { pkgs, userconf, ... }:
    let
      inherit (import ../../../lib/pkgs.nix pkgs) mcRouter;
      inherit (import ../../../lib/minecraft.nix { inherit pkgs; }) routerPort ports;
      backend = port: "127.0.0.1:${toString port}";
    in
    {
      imports = [
        inputs.nix-minecraft.nixosModules.minecraft-servers
      ]
      ++ (with self.nixosModules; [
        minecraftComp
        minecraftCobbleverse
      ]);

      users.users.${userconf.username}.extraGroups = [ "minecraft" ];

      services.minecraft-servers = {
        enable = true;
        eula = true;
        openFirewall = false;
        dataDir = "/var/lib/minecraft";
        user = "minecraft";
        group = "minecraft";

        managementSystem.tmux = {
          enable = true;
          socketPath = name: "/run/minecraft/${name}.sock";
        };
      };

      networking.firewall.allowedTCPPorts = [ routerPort ];

      systemd.services.mc-router = {
        description = "Minecraft hostname router";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];

        serviceConfig = {
          ExecStart = ''
            ${mcRouter}/bin/mc-router \
              -port ${toString routerPort} \
              -mapping ${userconf.cobbleDom}=${backend ports.cobbleverse} \
              -mapping ${userconf.abelDom}=${backend ports.comp} 
          '';
          DynamicUser = true;
          Restart = "on-failure";
          RestartSec = "5s";

          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
        };
      };
    };
}
