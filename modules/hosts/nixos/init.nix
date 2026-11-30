# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{ self, ... }:
{
  flake.nixosModules.init = { pkgs, userconf, ... }: {

    system.stateVersion = "26.11";

    imports = with self.nixosModules; [
      disko
      preservation
    ];

    networking.networkmanager.enable = true;

    users.users.root.initialPassword = "changeme";

    boot.initrd.availableKernelModules = [
      "vmd"
      "xhci_pci"
      "ahci"
      "nvme"
      "sd_mod"
    ];

    boot.loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    programs.git.enable = true;

    system.activationScripts.pinfile.text = ''
      install -d -m 0700 -o root -g root /var/lib/secrets
      if [ ! -s /var/lib/secrets/${userconf.username}.hash ]; then
        umask 077
        ${pkgs.mkpasswd}/bin/mkpasswd -m yescrypt changeme > /var/lib/secrets/${userconf.username}.hash
        chmod 0400 /var/lib/secrets/${userconf.username}.hash
      fi
    '';

    system.activationScripts.users.deps = [ "pinfile" ];
  };
}
