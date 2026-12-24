# Services

Services config for various purposes.

## [wifi](../system/wifi.nix)

PEAP-MSCHAPv2 profile for NTNU's eduroam. The server identity and the pinned root CA are set in `wifi.nix`, and the CA is fetched in [`lib/pkgs.nix`](../../lib/pkgs.nix). The values come from NTNU's eduroam CAT profile.

The password is never in the store. `ensureProfiles` runs the generated keyfile through `envsubst`, with `/var/lib/secrets/eduroam.env` as the systemd `EnvironmentFile`. The result goes to `/run/NetworkManager/system-connections/eduroam.nmconnection` as `0600 root`.
Create the secret with the `mkedupass` alias.

The CA certificate is a world readable path in the store. That is intended: it is a public certificate and `wpa_supplicant` must be able to read it.

## [satisfactory](./satisfactory.nix)

Based on [this gist](https://gist.github.com/dunderrrrrr/98339b04ad457f688110ab78ac827b63).

Game data lives in `/var/lib/satisfactory`.

## [minecraft](./minecraft/README.md)

Minecraft servers with mc-router in front of them. See the folder README.
