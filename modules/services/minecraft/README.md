# Minecraft

The host imports only `minecraft`. It imports the two servers and sets up the shared parts.

| File                                 | What it does                                                                           |
| ------------------------------------ | -------------------------------------------------------------------------------------- |
| [minecraft.nix](./minecraft.nix)     | Shared setup (data dir, tmux sockets, EULA), mc-router, firewall. Imports the servers. |
| [comp.nix](./comp.nix)               | Purpur server `comp`, for the achievemetnserver with BlueMap web map.                  |
| [cobbleverse.nix](./cobbleverse.nix) | COBBLEVERSE modpack server `cobbleverse`.                                              |

## Ports and routing

mc-router listens on public port 25565 and reads the hostname from the client handshake.

- `mc.<topDom>` goes to `cobbleverse` (`127.0.0.1:25566`).
- Any other hostname or the raw IP goes to `comp` (`127.0.0.1:25567`).
- Ports are in `ports` in [`lib/minecraft.nix`](../../../lib/minecraft.nix). Servers bind to `127.0.0.1`, so only 25565 is open in the firewall.
- `mc.<topDom>` also serves the BlueMap site over HTTPS (port 443). One DNS record covers both.
- mc-router is built from source in [`lib/pkgs.nix`](../../../lib/pkgs.nix) because nixpkgs has no package. v1.57.2 is the newest release that builds with nixpkgs' Go (1.27.4).
- Add a server: write a module like `comp.nix`, import it in `minecraft.nix`, give it a port in `ports` in `lib/minecraft.nix`, and add a `-mapping` line for its hostname in `minecraft.nix`.

Start and console, per server (`comp` or `cobbleverse`):

```
systemctl start minecraft-server-<name>
tmux -S /run/minecraft/<name>.sock attach
```

## JVM flags

`jvmOpts { heapGB; kind; }` in [`lib/minecraft.nix`](../../../lib/minecraft.nix) builds the flag string. `kind` is `"plugin"` or `"modded"`.

- Base: [Aikar's flags](https://docs.papermc.io/paper/aikars-flags) with G1GC, and `-Xms` equal to `-Xmx`.
- `heapGB > 12` switches five flags to the large-heap values (`G1NewSizePercent`, `G1MaxNewSizePercent`, `G1HeapRegionSize`, `G1ReservePercent`, `InitiatingHeapOccupancyPercent`). A heap of exactly 12 GB uses the small set.
- `"modded"` adds `ReservedCodeCacheSize=400M`, `-DontCompileHugeMethods` and `AllocatePrefetchStyle=3`, from [brucethemoose's benchmarks](https://github.com/brucethemoose/Minecraft-Performance-Flags-Benchmarks).
- Each server package brings its own Java, so the servers can run different versions. A flag that one JVM does not know stops it from starting. Before adding a flag, run `java -XX:+UnlockExperimentalVMOptions <flag> -version` with every server's Java. Look at the package's `bin/minecraft-server` script to find that Java.
- The function uses only G1GC. To try another collector, measure it with `spark` on the real server first.

## comp and BlueMap

BlueMap runs inside the server and serves the map on `127.0.0.1:8100`. nginx proxies `mc.<topDom>` to it and handles TLS.

- Tiles are stored in `/var/lib/minecraft/comp/bluemap/web`.
- Nix generates the plugin config (`plugins/BlueMap/`). Edit it in `comp.nix`, then restart the server.
- Console: `tmux -S /run/minecraft/comp.sock send-keys 'bluemap tasks' Enter`, then read `logs/latest.log`.
- Map stays black? Run `bluemap purge <map>` and `bluemap update <map>`.

## cobbleverse

COBBLEVERSE 1.8.1 (Modrinth modpack, Fabric 1.21.1, Cobblemon 1.8.4).

- The module holds only the pack URL and hash. It reads the mod list (`modrinth.index.json`) from the zip at eval time (import-from-derivation), so evaluating the host unzips the 232 MB pack first.
- It installs the mods marked server-side, plus the libraries `athena` and `fusion` (the manifest marks them client-only, but server mods need them, or Fabric stops with "Incompatible mods found"). Resource packs and shaders are left out.
- `datapacks/` is loaded by the pack's Global Packs mod. `datapacks/extra/` is optional, so `initial-enabled-packs` enables Terralith, Hoenn, Johto and Sinnoh. This works only when the world is first created. Terralith is listed first, as in the pack's own setup function, so it loads before the structure pack. Check the order with `datapack list`. Later, use `datapack enable` in the console, or make a new world.
- `config/` and `datapacks/` are copied at every start, so edits on disk are lost. Edit them in the module.
- Players need the same COBBLEVERSE 1.8.1 pack from Modrinth, which carries the resource packs.
- Update: change the `.mrpack` URL and hash in `cobbleverse.nix`, then test a fresh world. If the server stops with "Incompatible mods", add the missing library to `serverLibs`.
