let
  homeconf = (import ./homes.nix).default;
in
{
  default = {
    username = homeconf.username;
    displayname = homeconf.displayname;
    key = null;
    nvidia = false;
    bisync = false;
    host = "init";
    path = "/etc/nixos";
    state = "26.11";
    wifiboard = "wlp0s20f3";
    disk = "sda";
    home = "headless";
    macaddress = null;
    mounttmp = true;
    system = "x86_64-linux";
    extra = [ ];
  };

  hosts = {
    T2000 = {
      host = "T2000";
      wifiboard = "eth";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMa7/X+I2BUnqYYtpIF33llzsJkU214MWAA7R5JOM94i sofushl@T2000";
      disk = "nvme-WDC_PC_SN730_SDBPNTY-512G-1006_211613801074";
      nvidia = true;
      mounttmp = false;
      macaddress = "48:9e:bd:75:c0:68";
    };
    Aspire = {
      host = "Aspire";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICSIsf/7nVF/zBnRUB2ekOhECX7S1H75lq+8l+idSjbC sofushl@Aspire";
      disk = "nvme0n1";
      home = "niriMin";
      extra = [
        "obsidian"
        "vscodium"
      ];
    };
    Elitebook = {
      host = "Elitebook";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGAcSwH3R5VjlCT0zu2lpH9uMB9wjRbKhBY7uSsceQF2 sofushl@Elitebook";
      disk = "nvme-SAMSUNG_MZVLQ512HALU-000H1_S4UHNF3R381845";
      home = "niriMax";
      extra = [ "fingerprint" ];
      bisync = true;
      mounttmp = false;
    };
    Zbook = {
      host = "Zbook";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBy09roMaMEGDDAw8M7eEjHbmxlyiPBAgoOxh6N5qou+ sofushl@Zbook";
      disk = "nvme-WDC_PC_SN730_SDBPNTY-512G-1006_2122FK486308";
      home = "niriMax";
      extra = [ "homeMonitor" ];
      bisync = true;
      nvidia = true;
      mounttmp = false;
      windows-esp-label = "7e3c9738-c768-454e-93b2-281d01df73db";
    };

    Lenovo = {
      host = "Lenovo";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDWrMHaQJytYaXu8akiijr+eAs+Psa1w6T0yLawLMk4d sofushl@Lenovo";
      wifiboard = "wlp0s26u1u4i2";
      home = "niriMin";
    };

    init = {
      host = "init";
    };
  };
}
