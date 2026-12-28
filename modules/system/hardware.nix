# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.hardware =
    {
      config,
      lib,
      pkgs,
      modulesPath,
      ...
    }:

    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot = {
        loader = {
          systemd-boot.enable = true;
          systemd-boot.configurationLimit = 3;
          efi.canTouchEfiVariables = true;
        };

        kernelPackages = pkgs.linuxPackages_latest;

        kernelModules = [ "kvm-intel" ];

        kernelParams = [
          "intel_pstate=active"
          "consoleblank=300"
          "intel_iommu=on"
          "iommu=pt"
        ];

        initrd = {
          enable = true;
          systemd.fido2.enable = true;
          availableKernelModules = [
            "vmd"
            "xhci_pci"
            "ehci_pci"
            "ahci"
            "nvme"
            "usb_storage"
            "sd_mod"
            "usbhid"
            "rtsx_pci_sdmmc"
            "thunderbolt"
          ];
        };

      };

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
      hardware.graphics.enable = true;
    };
}
