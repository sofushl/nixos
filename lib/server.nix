{ pkgs, ... }:

rec {
  topDom = "privatedns.org";

  homeDom = "sofus.${topDom}";
  cloudDom = "cloud.${homeDom}";
  aiDom = "ai.${homeDom}";
  rgbDom = "rgb.${homeDom}";
  sfDom = "sf.${homeDom}";
  vaultDom = "vault.${homeDom}";

  abelDom = "abellan.${topDom}";
  cobbleDom = "cobblemon.${topDom}";

  domains = [
    homeDom
    cloudDom
    aiDom
    rgbDom
    sfDom
    vaultDom
    abelDom
    cobbleDom
  ];

  gitServices = [
    {
      name = "portfolio";
      subdir = "/dist";
      repo = "https://github.com/sofushl/portfolio.git";
      domain = homeDom;
      build = ''
        bun ci
        bun run gen
        bun run build
      '';
      pack = with pkgs; [
        bun
        gh
        jq
      ];
      buildEnv = "/var/lib/secrets/portfolio.env";
      locations = {
        "/" = {
          tryFiles = "$uri $uri/ /index.html";
        };
        "/email" = {
          proxyPass = "http://127.0.0.1:3012";
        };
      };
    }
    {
      name = "email-backend";
      repo = "https://github.com/sofushl/email-backend.git";
      start = "./target/release/email-backend";
      build = "cargo build --release --locked";
      port = 3012;
      env = {
        CARGO_HOME = "/var/www/email-backend/.cargo";
        PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
      };
      pack = with pkgs; [
        cargo
        stdenv.cc
        pkg-config
        openssl
      ];
    }
    {
      name = "AbaCordium";
      repo = "https://github.com/AbaCord/AbaCordium.git";
      build = "bun ci";
      start = "bun run start";
      pack = [ pkgs.bun ];
    }
    {
      name = "AbaCorrodium";
      repo = "https://github.com/AbaCord/AbaCorrodium.git";
      start = "./target/release/abacorrodium";
      build = "cargo build --release --locked";
      pack = with pkgs; [
        cargo
        stdenv.cc
      ];
    }
    {
      name = "LightsUI";
      repo = "https://github.com/sofushl/LightsUI.git";
      start = "./target/release/LightsUI";
      build = ''
        cargo build --release --locked && \
        topcoat asset bundle --release
      '';
      port = 4210;
      domain = rgbDom;
      env = {
        CARGO_HOME = "/var/www/LightsUI/.cargo";
        PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
        IP = "http://192.168.1.100/";
      };
      pack = with pkgs; [
        cargo
        stdenv.cc
        pkg-config
        openssl
        topcoat-cli
      ];
      locations = {
        "/" = {
          proxyPass = "http://127.0.0.1:4210";
          extraConfig = ''
            allow 127.0.0.1;
            allow ::1;
            allow 192.168.1.0/24;
            deny all;
          '';
        };
      };
    }
  ];

  prioServiceConfig =
    {
      memoryHighGB,
      memoryMaxGB,
    }:
    {
      CPUWeight = 500;
      IOWeight = 500;
      OOMScoreAdjust = 100;
      MemoryHigh = "${toString memoryHighGB}G";
      MemoryMax = "${toString memoryMaxGB}G";
      MemorySwapMax = 0;
    };
}
