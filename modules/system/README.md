# System

NixOS and hardware modules at root level: audio, bluetooth, disko, hardware, lanzaboote, nvidia, preservation, server, tmux, wifi. Also the NixOS halves of niri and cosmic.


### Chromecast

to allow chromecast through chromium browser add

```nix
networking.firewall.allowedUDPPortRanges = [
  {
    from = 32768;
    to = 61000;
  }
];
```


### Imperative apps (`imperative.nix`)

Flatpak, AppImage and Wine, with persistence to survive root wipe.
