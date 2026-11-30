# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.nixosModules.nextcloudServer =
    {
      userconf,
      pkgs,
      ...
    }:

    # REQUIRES PRESERVATION OF "/var/lib/nextcloud" AND "/var/lib/postgresql/"

    {
      services.nextcloud = {
        enable = true;
        hostName = userconf.cloudDom;
        https = true;
        database.createLocally = true;
        package = pkgs.nextcloud35;

        config = {
          dbtype = "pgsql";
          dbname = "nextcloud";
          dbuser = "nextcloud";
        };

        settings = {
          maintenance_window_start = 2;
          default_phone_region = "NO";
          integrity.check.disabled = false;
          log_type = "file";
          overwriteprotocol = "https";
        };

        phpOptions = {
          catch_workers_output = "yes";
          display_errors = "stderr";
          error_reporting = "E_ALL & ~E_DEPRECATED & ~E_STRICT";
          expose_php = "Off";
          "opcache.fast_shutdown" = "1";
          "opcache.interned_strings_buffer" = "16";
          "opcache.max_accelerated_files" = "10000";
          "opcache.memory_consumption" = "128";
          "opcache.revalidate_freq" = "1";
          output_buffering = "0";
          short_open_tag = "Off";
        };

        appstoreEnable = true;
        autoUpdateApps.enable = true;

        caching.redis = true;

        poolSettings = {
          pm = "dynamic";
          "pm.max_requests" = "500";
          "pm.status_path" = "/status";
          "pm.max_children" = "6";
          "pm.start_servers" = "2";
          "pm.min_spare_servers" = "1";
          "pm.max_spare_servers" = "3";
        };
      };

      systemd.services.phpfpm-nextcloud.serviceConfig = {
        Nice = 10;
        CPUQuota = "300%";
      };
      systemd.services.postgresql.serviceConfig = {
        Nice = 10;
        CPUQuota = "200%";
      };

      services.nginx.virtualHosts = {
        ${userconf.cloudDom} = {
          forceSSL = true;
          enableACME = true;
          extraConfig = ''
            add_header X-Content-Type-Options nosniff;
            add_header X-Robots-Tag "noindex, nofollow";
            add_header X-Permitted-Cross-Domain-Policies none;
            add_header X-Frame-Options sameorigin;
            add_header Referrer-Policy no-referrer;
            allow 192.168.0.0/24;
            allow 127.0.0.1;
            allow ::1;
            #deny all;
          '';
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
      };
    };
}
