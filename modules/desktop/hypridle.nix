# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.hypridle =
    { pkgs, lib, ... }:
    let
      lock = "${pkgs.procps}/bin/pidof hyprlock || ${lib.getExe pkgs.hyprlock}";
      niri = "${pkgs.niri}/bin/niri";
      loginctl = "${pkgs.systemd}/bin/loginctl";
    in
    {
      services.hypridle = {
        enable = true;

        settings = {
          general = {
            lock_cmd = lock;
            before_sleep_cmd = "${loginctl} lock-session";
            after_sleep_cmd = "${niri} msg action power-on-monitors";

            inhibit_sleep = 1;
            ignore_dbus_inhibit = false;
          };

          listener = [
            {
              timeout = 300;
              on-timeout = "${loginctl} lock-session";
            }
            {
              timeout = 600;
              on-timeout = "${niri} msg action power-off-monitors";
              on-resume = "${niri} msg action power-on-monitors";
            }
          ];
        };
      };
    };
}
