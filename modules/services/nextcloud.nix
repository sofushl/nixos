# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.nextcloudServer =
    {
      userconf,
      pkgs,
      lib,
      ...
    }:

    # REQUIRES PRESERVATION OF "/var/lib/nextcloud" AND "/var/lib/postgresql/"

    let
      block = false;
    in
    {
      services.nextcloud = {
        enable = true;
        hostName = userconf.cloudDom;
        https = true;
        database.createLocally = true;
        package = pkgs.nextcloud35;
        caching.redis = true;
        appstoreEnable = false;

        config = {
          dbtype = "pgsql";
          dbname = "nextcloud";
          dbuser = "nextcloud";
        };

        settings = {
          maintenance_window_start = 2;
          default_phone_region = "NO";
          log_type = "file";
          overwriteprotocol = "https";
        };

        phpOptions = {
          catch_workers_output = "yes";
          display_errors = "stderr";
          error_reporting = "E_ALL & ~E_DEPRECATED & ~E_STRICT";
          expose_php = "Off";
          output_buffering = "0";
          short_open_tag = "Off";
          allow_url_include = "Off";
          "session.upload_progress.enabled" = "0";
          "pcre.jit" = "0";
          "opcache.jit" = "disable";
          "opcache.jit_buffer_size" = "0";
          "opcache.interned_strings_buffer" = "16";
          "opcache.max_accelerated_files" = "10000";
          "opcache.memory_consumption" = "128";
          "opcache.revalidate_freq" = "1";
          disable_functions = lib.concatStringsSep "," [
            "dl"
            "pcntl_exec"
            "passthru"
            "popen"
            "shell_exec"
            "system"
          ];
        };

        poolSettings = {
          pm = "dynamic";
          "pm.max_requests" = "500";
          "pm.max_children" = "3";
          "pm.start_servers" = "1";
          "pm.min_spare_servers" = "1";
          "pm.max_spare_servers" = "2";
        };
      };

      systemd.services = {
        phpfpm-nextcloud.serviceConfig = {
          Nice = 10;
          CPUQuota = "300%";
          MemoryDenyWriteExecute = lib.mkForce true;
        };
        postgresql.serviceConfig = {
          Nice = 10;
          CPUQuota = "200%";
        };
      };

      services.postgresql = {
        enable = true;
        ensureDatabases = [ "nextcloud" ];
        ensureUsers = [
          {
            name = "nextcloud";
            ensureDBOwnership = true;
          }
        ];
        settings = {
          autovacuum_vacuum_scale_factor = 0.05;
          autovacuum_analyze_scale_factor = 0.02;
        };
      };

      services.nginx = {
        appendHttpConfig = ''
          map "$request_method:$uri" $nextcloud_login_key {
            default "";
            "~^POST:/(index\.php/)?login(/|$)" $binary_remote_addr;
          }
          limit_req_zone $nextcloud_login_key zone=nextcloud_login:10m rate=10r/m;
        '';
        virtualHosts.${userconf.cloudDom} = {
          forceSSL = true;
          useACMEHost = userconf.homeDom;
          extraConfig = ''
            limit_req zone=nextcloud_login burst=5 nodelay;
            limit_req_status 429;
            add_header X-Content-Type-Options nosniff;
            add_header X-Robots-Tag "noindex, nofollow";
            add_header X-Permitted-Cross-Domain-Policies none;
            add_header X-Frame-Options sameorigin;
            add_header Referrer-Policy no-referrer;
            ${lib.optionalString block ''
              allow 192.168.1.0/24;
              allow 127.0.0.1;
              allow ::1;
              deny all;
            ''}
          '';
        };
      };

      environment.etc."fail2ban/filter.d/nextcloud.conf".text = ''
        [Definition]
        failregex = ^\{.*"remoteAddr":"<ADDR>".*"message":"Login failed:.*$
                    ^\{.*"remoteAddr":"<ADDR>".*"message":"Trusted domain error\..*$
        ignoreregex =
      '';
      services.fail2ban.jails.nextcloud.settings = {
        enabled = true;
        filter = "nextcloud";
        logpath = "/var/lib/nextcloud/data/nextcloud.log";
        maxretry = 5;
        findtime = "10m";
        bantime = "1h";
      };
    };
}
