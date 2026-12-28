# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.browser =
    {
      config,
      pkgs,
      userconf,
      ...
    }:
    let
      c = userconf.theme;
    in
    {

      # REQUIRES PRESERVATION OF "$HOME/.librewolf"

      home.file.".config/mozilla/firefox".source =
        config.lib.file.mkOutOfStoreSymlink "/home/${userconf.username}/.librewolf";

      programs.librewolf = {
        enable = true;
        package = pkgs.${userconf.browser};

        settings = {
          "librewolf.webgl.prompt" = false;
          "identity.fxaccounts.enabled" = true;
          "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
          "browser.policies.runOncePerModification.setDefaultSearchEngine" = "DuckDuckGo";
          "browser.toolbars.bookmarks.visibility" = "never";
          "privacy.resistFingerprinting" = false;
          "privacy.fingerprintingProtection" = true;
          "privacy.fingerprintingProtection.pbmode" = true;
          "privacy.fingerprintingProtection.overrides" = "+AllTargets,-CSSPrefersColorScheme";
          "layout.css.prefers-color-scheme.content-override" = 0;
          "media.peerconnection.ice.default_address_only" = false;
          "browser.compactmode.show" = true;
          "browser.uidensity" = 1;
          "widget.use-xdg-desktop-portal.file-picker" = 1;
          "widget.use-xdg-desktop-portal.mime-handler" = 1;
          "widget.use-xdg-desktop-portal.open-uri" = 1;
          "widget.wayland.fractional-scale.enabled" = true;
        };

        profiles.default = {
          isDefault = true;

          userChrome = ''
            :root {
              --lwt-accent-color: ${c.bg.primary} !important;
              --toolbar-bgcolor: ${c.bg.primary} !important;
              --toolbar-color: ${c.text.primary} !important;
              --toolbar-field-background-color: ${c.bg.primary} !important;
              --toolbar-field-focus-background-color: ${c.bg.primary} !important;
              --toolbar-field-color: ${c.text.primary} !important;
              --toolbar-field-border-color: ${c.inactive} !important;
              --toolbar-field-focus-border-color: ${c.primary} !important;
              --sidebar-background-color: ${c.bg.primary} !important;
              --sidebar-text-color: ${c.text.primary} !important;
              --arrowpanel-background: ${c.bg.primary} !important;
              --arrowpanel-color: ${c.text.primary} !important;
              --arrowpanel-border-color: ${c.inactive} !important;
              --tab-background-color: ${c.bg.primary} !important;
              --tab-background-color-hover: ${c.bg.secondary} !important;
              --tab-background-color-selected: ${c.bg.secondary} !important;
              --color-accent-primary: ${c.primary} !important;
              --button-primary-bgcolor: ${c.primary} !important;
              --focus-outline-color: ${c.primary} !important;
              --tab-loading-fill: ${c.primary} !important;
              --link-color: ${c.primary} !important;
              accent-color: ${c.primary} !important;
            }

            *, *::before, *::after {
              border-radius: 0 !important;
            }

            #back-button,
            #forward-button,
            .titlebar-close,
            #window-controls .window-close {
              display: none !important;
            }

            :is(#navigator-toolbox, #TabsToolbar, #nav-bar, #PersonalToolbar) {
              background-color: ${c.bg.primary} !important;
              color: ${c.text.primary} !important;
              border: none !important;
            }

            menuitem:hover,
            treechildren::-moz-tree-row(selected) {
              background-color: ${c.primary} !important;
              color: ${c.text.selected} !important;
            }

            .tab-background {
              border: none !important;
              box-shadow: none !important;
            }

            .tab-background[selected] {
              border-bottom: 2px solid ${c.primary} !important;
            }

            #navigator-toolbox {
              display: grid !important;
              grid-template-columns: max-content minmax(0, 1fr) !important;
            }

            #urlbar-container {
              min-width: 20em !important;
            }

            .titlebar-spacer[type="pre-tabs"] {
              display: none !important;
            }

            #titlebar {
              display: contents !important;
            }

            #nav-bar {
              grid-area: 1 / 1 !important;
            }

            #TabsToolbar {
              grid-area: 1 / 2 !important;
              overflow: hidden !important;
            }

            #toolbar-menubar,
            #PersonalToolbar,
            #navigator-toolbox > :not(#titlebar, #nav-bar, #TabsToolbar) {
              grid-column: 1 / -1 !important;
            }
          '';

          search = {
            default = "ddg";
            force = true;
            order = [
              "ddg"
              "wikipedia"
              "np"
              "no"
              "nw"
            ];

            engines = {
              nix-options = {
                name = "Nix Options";
                urls = [ { template = "https://search.nixos.org/options?query={searchTerms}"; } ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@no" ];
              };

              nix-packages = {
                name = "Nix Packages";
                urls = [ { template = "https://search.nixos.org/packages?query={searchTerms}"; } ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@np" ];
              };

              nixos-wiki = {
                name = "NixOS Wiki";
                urls = [ { template = "https://wiki.nixos.org/w/index.php?search={searchTerms}"; } ];
                iconMapObj."16" = "https://wiki.nixos.org/favicon.ico";
                definedAliases = [ "@nw" ];
              };

              google.metaData.alias = "@g";
              wikipedia.metaData.alias = "@w";

              bing.metaData.hidden = true;
              perplexity.metaData.hidden = true;
            };
          };
        };
      };
    };
}
