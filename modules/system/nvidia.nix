# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.nvidia =
    { config, lib, ... }:
    {
      services.xserver.videoDrivers = [ "nvidia" ];
      hardware.graphics.enable = true;

      boot.kernelParams = [ "nvidia_drm.fbdev=0" ];

      powerManagement.cpuFreqGovernor = lib.mkForce "performance";
      environment.sessionVariables = {
        __NV_PRIME_RENDER_OFFLOAD = "1";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        __VK_LAYER_NV_optimus = "NVIDIA_only";
      };

      hardware.nvidia = {
        modesetting.enable = true;
        nvidiaSettings = true;
        branch = "latest";

        open = false;

        powerManagement.enable = true;
        powerManagement.finegrained = true;

        prime = {
          offload.enable = true;
          offload.enableOffloadCmd = true;
          intelBusId = "PCI:0:2:0";
          nvidiaBusId = "PCI:1:0:0";
        };
      };
    };
}
