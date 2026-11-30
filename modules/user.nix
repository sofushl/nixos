# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ self, inputs, ... }:

# REQUIRES HOME AND NIXOS IMPORT "user"

{
  flake.nixosModules.user =
    {
      userconf,
      pkgs,
      ...
    }:
    {
      users = {
        users.${userconf.username} = {
          isNormalUser = true;
          description = userconf.displayname;

          extraGroups = [ "wheel" ];

          hashedPasswordFile = "/var/lib/secrets/${userconf.username}.hash";

          openssh.authorizedKeys.keys = userconf.sshkeys;
        };

        mutableUsers = false;
      };
    };

  flake.nixosModules.home = { userconf, ... }: {

    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "back";
      extraSpecialArgs = { inherit userconf inputs; };
      users.${userconf.username}.imports = [
        self.homeModules.${userconf.home}
      ]
      ++ map (m: self.homeModules.${m}) userconf.extra;
    };
  };

  flake.homeModules.user =
    {
      userconf,
      ...
    }:
    {
      home = {
        username = userconf.username;
        stateVersion = userconf.state;
        homeDirectory = "/home/${userconf.username}";
      };

      programs.nh = {
        enable = true;
        flake = userconf.path;

        clean = {
          enable = true;
        };
      };
    };
}
