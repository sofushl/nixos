# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.rclone =
    {
      userconf,
      config,
      lib,
      pkgs,
      ...
    }:
    let
      rcloneExe = lib.getExe config.programs.rclone.package;
      bisyncCmd = lib.concatStringsSep " --exclude " [
        "${rcloneExe} bisync nextcloud: ${userconf.cloud} --resilient --recover --conflict-resolve newer --checkers 2 --tpslimit 10"
        "'.venv'"
        "'node_modules'"
        "'.Trash-*'"
      ];
    in
    {

      # REQUIRES PRESERVATION OF "$HOME/.config/rclone/nextcloud.pass" "$HOME/.cache/rclone"

      programs.rclone = {
        enable = true;
        remotes.nextcloud = {
          config = {
            type = "webdav";
            url = "https://${userconf.nextcloud}/remote.php/dav/files/${userconf.nextclouduser}/";
            vendor = "nextcloud";
            user = userconf.nextclouduser;
          };
          secrets.pass = "${config.xdg.configHome}/rclone/nextcloud.pass";

          mounts."" = {
            enable = !userconf.bisync;
            autoMount = true;
            mountPoint = userconf.cloud;
            options = {
              vfs-cache-max-age = "24h";
              vfs-cache-max-size = "10G";
              dir-cache-time = "30s";
              poll-interval = "0";
            };
          };
        };
      };

      systemd.user.services."unit-status-failure-notify@" = lib.mkIf userconf.bisync {
        Unit.Description = "Notify about failure of %i";
        Service = {
          Type = "oneshot";
          ExecStart = "${pkgs.writeShellScript "notify-failure" ''
            stamp="$2/rclone-bisync/last-success"
            if [ -r "$stamp" ]; then
              last=$(cat "$stamp")
            else
              last="never"
            fi
            ${lib.getExe pkgs.libnotify} --urgency=critical -i error \
              "$1 failed" "Last bisync success: $last"
          ''} %i %S";
        };
      };

      systemd.user.services.rclone-bisync-nextcloud = lib.mkIf userconf.bisync {
        Unit = {
          Description = "Bisync ${userconf.cloud} with Nextcloud";
          OnFailure = [ "unit-status-failure-notify@%n.service" ];
        };
        Service = {
          Type = "oneshot";
          Nice = 19;
          IOSchedulingClass = "idle";
          StateDirectory = "rclone-bisync";
          ExecStart = bisyncCmd;
          ExecStartPost = "${pkgs.runtimeShell} -c '${pkgs.coreutils}/bin/date > %S/rclone-bisync/last-success'";
        };
      };

      systemd.user.timers.rclone-bisync-nextcloud = lib.mkIf userconf.bisync {
        Unit.Description = "Run nextcloud bisync periodically";
        Timer = {
          OnBootSec = "1m";
          OnUnitActiveSec = "2m";
        };
        Install.WantedBy = [ "timers.target" ];
      };
    };
}
