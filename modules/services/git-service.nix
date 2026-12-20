# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.gitService =
    {
      userconf,
      pkgs,
      lib,
      ...
    }:

    # REQURIES PRESERVATION OF "/var/www"

    let
      serviceDefaults = {
        name = throw "gitServices: name is required";
        subdir = "/";
        repo = throw "gitServices: repo is required";
        domain = null;
        port = null;
        build = "";
        start = null;
        envFile = null;
        env = { };
        pack = [ ];
        locations = { };
      };
      withDefaults = service: serviceDefaults // service;
      gitServices = map withDefaults (userconf.gitServices);

      running = lib.filter (service: service.start != null) gitServices;
      forwarded = lib.filter (service: service.domain != null) gitServices;

      pack = with pkgs; [
        git
        bash
      ];

      user = service: "app-${lib.toLower service.name}";
      hardening = service: {
        User = (user service);
        Group = (user service);
        ProtectSystem = "strict";
        ReadWritePaths = [ "/var/www/${service.name}" ];
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
        PrivateDevices = true;

        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;

        RestrictSUIDSGID = true;
        RestrictRealtime = true;
        LockPersonality = true;

        CapabilityBoundingSet = "";
        AmbientCapabilities = "";

        UMask = if service.start == null && service.domain != null then "0022" else "0077";
      };
    in
    {
      environment.systemPackages = pack;

      programs.nix-ld.enable = true;

      users.users = lib.listToAttrs (
        map (service: {
          name = (user service);
          value = {
            isSystemUser = true;
            group = (user service);
            home = "/var/www/${service.name}";
          };
        }) gitServices
      );
      users.groups = lib.listToAttrs (
        map (service: {
          name = (user service);
          value = { };
        }) gitServices
      );

      systemd.tmpfiles.rules = [
        "d /var/www 0755 root root -"
      ]
      ++ lib.concatMap (service: [
        "d /var/www/${service.name} 0755 ${(user service)} ${(user service)} -"
        "Z /var/www/${service.name} - ${(user service)} ${(user service)} -"
      ]) gitServices;

      security.polkit.enable = true;
      security.polkit.extraConfig = ''
        polkit.addRule(function(action, subject) {
          var owners = ${
            builtins.toJSON (
              lib.listToAttrs (
                map (service: lib.nameValuePair "app-${service.name}.service" (user service)) running
              )
            )
          };
          if (action.id == "org.freedesktop.systemd1.manage-units" &&
              action.lookup("verb") == "restart" &&
              owners[action.lookup("unit")] === subject.user) {
            return polkit.Result.YES;
          }
        });
      '';

      systemd.services = lib.listToAttrs (
        map (service: {
          name = "git-update-${service.name}";
          value = {
            path = pack ++ service.pack;
            environment = {
              HOME = "/var/www/${service.name}";
              GIT_CONFIG_COUNT = "1";
              GIT_CONFIG_KEY_0 = "safe.directory";
              GIT_CONFIG_VALUE_0 = "/var/www/${service.name}";
            }
            // service.env;
            after = [ "network-online.target" ];
            wants = [ "network-online.target" ];
            script = ''
              if [ ! -d /var/www/${service.name}/.git ]; then
                git clone ${service.repo} /var/www/${service.name}

                cd /var/www/${service.name}
                ${service.build}
                ${if (service.start == null) then "" else "systemctl restart app-${service.name}.service"}
              else
                remote=$(git -C /var/www/${service.name} ls-remote origin HEAD | cut -f1)
                if [ "$remote" = "$(cat /var/www/${service.name}/.deployed-commit 2>/dev/null || true)" ]; then
                  exit 0
                fi

                before=$(git -C /var/www/${service.name} rev-parse HEAD)
                echo "before: $before"
                git -C /var/www/${service.name} fetch origin
                git -C /var/www/${service.name} reset --hard origin/HEAD
                git -C /var/www/${service.name} checkout main

                cd /var/www/${service.name}

                after=$(git rev-parse HEAD)
                echo "after:  $after"
                deployed=$(cat .deployed-commit 2>/dev/null || true)

                if [ "$deployed" != "$after" ]; then
                  ${service.build}
                  ${if (service.start == null) then "" else "systemctl restart app-${service.name}.service"}
                  
                  printf '%s\n' "$after" > .deployed-commit
                fi
              fi
            '';
            serviceConfig = hardening service // {
              Type = "oneshot";
              Nice = 19;
              IOSchedulingClass = "idle";
              CPUQuota = "200%";
              EnvironmentFile = lib.mkIf (service ? envFile) service.envFile;
            };
          };
        }) gitServices
        ++ map (service: {
          name = "app-${service.name}";
          value = {
            path = pack ++ service.pack;
            environment = {
              HOME = "/var/www/${service.name}";
            }
            // lib.optionalAttrs (service.port != null) {
              PORT = toString service.port;
            }
            // service.env;
            script = ''
              cd /var/www/${service.name}
              ${service.start}
            '';
            serviceConfig = hardening service // {
              Type = "simple";
              Restart = "always";
              RestartSec = 5;
              EnvironmentFile = lib.mkIf (service ? envFile) service.envFile;
            };
            wantedBy = [ "multi-user.target" ];
          };
        }) running
      );

      systemd.timers = lib.listToAttrs (
        map (service: {
          name = "git-update-${service.name}";
          value = {
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnStartupSec = "1m";
              OnUnitActiveSec = "10m";
              RandomizedDelaySec = "2m";
              AccuracySec = "1m";
            };
          };
        }) gitServices
      );

      services.nginx.enable = true;

      services.nginx.virtualHosts = lib.listToAttrs (
        map (site: {
          name = site.domain;
          value = {
            forceSSL = true;
            enableACME = true;
            root = "/var/www/${site.name}${site.subdir}";
            locations = site.locations;

          };
        }) forwarded
      );
    };
}
