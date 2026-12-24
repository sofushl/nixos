{ pkgs, ... }:

{
  routerPort = 25565;
  ports = {
    comp = 25567;
    cobbleverse = 25566;
  };

  jvmOpts =
    {
      heapGB,
      kind,
    }:
    assert pkgs.lib.assertOneOf "kind" kind [
      "plugin"
      "modded"
    ];
    let
      large = heapGB > 12;

      aikar = [
        "-XX:+UseG1GC"
        "-XX:+ParallelRefProcEnabled"
        "-XX:MaxGCPauseMillis=200"
        "-XX:+UnlockExperimentalVMOptions"
        "-XX:+DisableExplicitGC"
        "-XX:+AlwaysPreTouch"
        "-XX:G1NewSizePercent=${if large then "40" else "30"}"
        "-XX:G1MaxNewSizePercent=${if large then "50" else "40"}"
        "-XX:G1HeapRegionSize=${if large then "16M" else "8M"}"
        "-XX:G1ReservePercent=${if large then "15" else "20"}"
        "-XX:G1HeapWastePercent=5"
        "-XX:G1MixedGCCountTarget=4"
        "-XX:InitiatingHeapOccupancyPercent=${if large then "20" else "15"}"
        "-XX:G1MixedGCLiveThresholdPercent=90"
        "-XX:G1RSetUpdatingPauseTimePercent=5"
        "-XX:SurvivorRatio=32"
        "-XX:+PerfDisableSharedMem"
        "-XX:MaxTenuringThreshold=1"
      ];

      modded = [
        "-XX:ReservedCodeCacheSize=400M"
        "-XX:-DontCompileHugeMethods"
        "-XX:AllocatePrefetchStyle=3"
      ];
    in
    pkgs.lib.concatStringsSep " " (
      [
        "-Xms${toString heapGB}G"
        "-Xmx${toString heapGB}G"
      ]
      ++ aikar
      ++ pkgs.lib.optionals (kind == "modded") modded
    );
}
