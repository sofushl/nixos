# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.onedrive =
    {
      userconf,
      lib,
      pkgs,
      ...
    }:
    {
      systemd.user.services.onedrive = {
        Unit = {
          Description = "OneDrive Client for Linux";
          After = [ "network-online.target" ];
          Wants = [ "network-online.target" ];
        };
        Service = {
          ExecStartPre = "/bin/sh -c 'sleep 15'";
          ExecStart = "${lib.getExe pkgs.onedrive} --monitor";
          Restart = "on-failure";
          RestartSec = 3;
          RestartPreventExitStatus = 126;
          TimeoutStopSec = 90;
        };
        Install.WantedBy = [ "default.target" ];
      };

      programs.onedrive = {
        enable = true;
        package = pkgs.onedrive;

        settings = {
          sync_dir = userconf.cloud;
          skip_dir = "node_modules|.Trash-1000";
          monitor_interval = "300";
          monitor_fullscan_frequency = "12";
          local_first = "true";
          bypass_data_preservation = "false";
        };
      };
    };
}
