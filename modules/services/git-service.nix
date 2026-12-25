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
        buildEnv = null;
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
      dir = service: "/var/www/${service.name}";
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
              [ -d ${dir service}/.git ] || git clone ${service.repo} ${dir service}
              cd ${dir service}

              git fetch origin
              git reset --hard origin/HEAD

              after=$(git rev-parse HEAD)
              if [ "$after" = "$(cat .deployed-commit 2>/dev/null || true)" ]; then
                exit 0
              fi

              ${service.build}
              ${lib.optionalString (service.start != null) "systemctl restart app-${service.name}.service"}
              printf '%s\n' "$after" > .deployed-commit
            '';
            serviceConfig = hardening service // {
              Type = "oneshot";
              Nice = 19;
              IOSchedulingClass = "idle";
              CPUQuota = "200%";
              EnvironmentFile = service.buildEnv;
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
            useACMEHost = userconf.homeDom;
            root = "/var/www/${site.name}${site.subdir}";
            locations = site.locations;

          };
        }) forwarded
      );
    };
}
