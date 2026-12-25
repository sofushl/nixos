# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.dnsUpdater =
    {
      userconf,
      lib,
      pkgs,
      ...
    }:
    {
      systemd.services.dns-update = {
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];

        serviceConfig = {
          Type = "oneshot";
          DynamicUser = true;

          LoadCredential = [
            "dns-urls:/var/lib/secrets/dns-urls"
          ];

          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
          NoNewPrivileges = true;
          RuntimeDirectory = "dns-update";
        };

        script = ''
          ${pkgs.gnugrep}/bin/grep -vE '^[[:space:]]*(#|$)' "$CREDENTIALS_DIRECTORY/dns-urls" > "$RUNTIME_DIRECTORY/dns-urls"

          ${pkgs.wget}/bin/wget \
            --quiet \
            --timeout=30 \
            --tries=3 \
            --output-document=/dev/null \
            --input-file="$RUNTIME_DIRECTORY/dns-urls"
        '';
      };

      systemd.timers.dns-update = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnBootSec = "1m";
          OnUnitActiveSec = "15m";
        };
      };
    };
}
