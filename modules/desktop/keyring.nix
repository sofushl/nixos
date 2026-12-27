# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.keyring =
    { pkgs, lib, ... }:
    {
      systemd.user = {
        targets.keyring-unlocked = {
          Unit = {
            Description = "Login keyring unlocked";
            PartOf = [ "graphical-session.target" ];
          };
        };

        services.keyring-unlock-wait = {
          Unit = {
            Description = "Wait for login keyring unlock";
            PartOf = [ "graphical-session.target" ];
            After = [ "graphical-session.target" ];
          };

          Service.ExecStart = lib.getExe (
            pkgs.writeShellScriptBin "keyring-unlock-wait" ''
              until ${pkgs.systemd}/bin/busctl --user get-property org.freedesktop.secrets \
                /org/freedesktop/secrets/aliases/default \
                org.freedesktop.Secret.Collection Locked 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q false; do
                ${pkgs.coreutils}/bin/sleep 1
              done
              ${pkgs.systemd}/bin/systemctl --user start keyring-unlocked.target
            ''
          );

          Install.WantedBy = [ "graphical-session.target" ];
        };

        services.polkit-gnome-authentication-agent-1 = {
          Unit = {
            Description = "Polkit gnome authentication agent";
            PartOf = [ "graphical-session.target" ];
            After = [ "graphical-session.target" ];
          };

          Service = {
            Type = "simple";
            ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
            Restart = "on-failure";
            RestartSec = 1;
            TimeoutStopSec = 10;
          };

          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
    };
}
