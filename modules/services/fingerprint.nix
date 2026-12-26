# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.fingerprint =
    {
      userconf,
      pkgs,
      lib,
      ...
    }:
    {
      services.fprintd.enable = true;
      security.pam.services = {
        login.fprintAuth = lib.mkForce true;
        greetd.fprintAuth = lib.mkForce true;
      };
    };

  flake.homeModules.fingerprint =
    { pkgs, lib, ... }:
    {
      programs.hyprlock.settings.auth.fingerprint = {
        enabled = true;
        ready_message = "Scan fingerprint";
        present_message = "Scanning…";
        retry_delay = 250;
      };

      services.hypridle.settings.general.lock_cmd = lib.mkForce ''
        ${pkgs.procps}/bin/pidof hyprlock || {
          if ${pkgs.systemd}/bin/systemctl --user is-active --quiet keyring-unlocked.target; then
            ${lib.getExe pkgs.hyprlock} --config ~/.config/hypr/hyprlock-fprint.conf
          else
            ${lib.getExe pkgs.hyprlock}
          fi
        }
      '';
    };
}
