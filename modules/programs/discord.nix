# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.discord =
    { pkgs, lib, ... }:

    # REQURIES PRESERVATION OF "$HOME/.config/discordcanary/"

    {
      programs.discord = {
        enable = true;
        package = pkgs.discord-canary;
        configName = "discordcanary";

        settings = {
          SKIP_HOST_UPDATE = true;
          DANGEROUS_ENABLE_DEVTOOLS_ONLY_ENABLE_IF_YOU_KNOW_WHAT_YOURE_DOING = true;
        };
      };

      systemd.user.services.discord-canary = {
        Unit = {
          Description = "Discord Canary";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service.ExecStart = "${lib.getExe pkgs.discord-canary} --start-minimized";
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
