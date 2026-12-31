{
  pkgs,
  name,
  config,
  inputs,
  osConfig,
  ...
}:

let
  extensions = inputs.nur.legacyPackages.${pkgs.stdenv.hostPlatform.system}.repos.rycee.firefox-addons;
in

{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    setAsDefaultBrowser = false;

    policies = {
      AutofillAddressEnabled = true;
      AutofillCreditCardEnabled = false;
      DisableAppUpdate = true;
      DisableFeedbackCommands = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableTelemetry = true;
      DontCheckDefaultBrowser = true;
      EnableTrackingProtection = {
        Value = true;
        Cryptomining = true;
        Fingerprinting = true;
      };
      NoDefaultBookmarks = true;
      OfferToSaveLogins = false;
    };

    profiles.${name} = {
      id = 0;
      inherit name;
      isDefault = true;

      extensions = {
        force = true;
        packages = with extensions; [
          bitwarden
          darkreader
          sponsorblock
          stylus
          ublock-origin
        ];
      };

      mods = [
        "906c6915-5677-48ff-9bfc-096a02a72379" # Floating Status Bar
        "c01d3e22-1cee-45c1-a25e-53c0f180eea8" # Ghost Tabs
        "c8d9e6e6-e702-4e15-8972-3596e57cf398" # Zen Back Forward
        "58649066-2b6f-4a5b-af6d-c3d21d16fc00" # Private Mode Highlighting
        # "e122b5d9-d385-4bf8-9971-e137809097d0" # No Top Sites
        # "803c7895-b39b-458e-84f8-a521f4d7a064" # Hide Inactive Workspaces
        "599a1599-e6ab-4749-ab22-de533860de2c" # Pimp your PiP
      ];

      pinsForce = true;
      pinsForceAction = "remove";

      containersForce = true;
      containers = {
        "1" = {
          id = 1;
          name = "Personal";
          icon = "fingerprint";
          color = "blue";
        };
        "2" = {
          id = 2;
          name = "Code";
          icon = "tree";
          color = "turquoise";
        };
        "3" = {
          id = 3;
          name = "Social";
          icon = "chill";
          color = "yellow";
        };
        "4" = {
          id = 4;
          name = "Selfhost";
          icon = "fence";
          color = "blue";
        };
        "5" = {
          id = 5;
          name = "Len";
          icon = "fruit";
          color = "purple";
        };
      };

      # `cat /proc/sys/kernel/random/uuid`
      spacesForce = true;
      spaces = {
        "1" = {
          name = "Personal";
          icon = "🧑‍💻";
          container = 1;
          theme = {
            type = "gradient";
            colors = [
              {
                red = 60;
                green = 85;
                blue = 115;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 45;
              }
            ];
            opacity = 0.8;
            texture = 0.5;
          };
        };
        "2" = {
          name = "Code";
          icon = "🐍";
          container = 2;
          theme = {
            type = "gradient";
            colors = [
              {
                red = 35;
                green = 115;
                blue = 65;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 45;
              }
            ];
            opacity = 0.8;
            texture = 0.5;
          };
        };
        "3" = {
          name = "Social";
          icon = "⌛";
          container = 3;
          theme = {
            type = "gradient";
            colors = [
              {
                red = 220;
                green = 160;
                blue = 40;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 50;
              }
            ];
            opacity = 0.8;
            texture = 0.5;
          };
        };
        "4" = {
          name = "Selfhost";
          icon = "🧩";
          container = 4;
          theme = {
            type = "gradient";
            colors = [
              {
                red = 40;
                green = 100;
                blue = 200;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 50;
              }
            ];
            opacity = 0.8;
            texture = 0.5;
          };
        };
      };

      search = {
        force = true;
        default = "ddg";
        privateDefault = "ddg";

        order = [
          "ddg"
          "google"
        ];

        engines = {
          "google".metaData.alias = "@g";

          "bing".metaData.hidden = true;
          "perplexity".metaData.hidden = true;
          "wikipedia".metaData.hidden = true;
        };
      };

      settings = {
        "app.normandy.api_url" = "";
        "app.normandy.enabled" = false;
        "breakpad.reportURL" = "";
        "browser.aboutConfig.showWarning" = false;
        "browser.aboutwelcome.enabled" = false;
        "browser.ai.control.default" = "blocked";
        "browser.bookmarks.openInTabClosesMenu" = false;
        "browser.cache.disk.enable" = false;
        "browser.compactmode.show" = true;
        "browser.crashReports.unsubmittedCheck.enabled" = false;
        "browser.ctrlTab.sortByRecentlyUsed" = true;
        "browser.discovery.enabled" = false;
        "browser.display.document_color_use" = 0;
        "browser.display.use_document_fonts" = 0;
        "browser.download.autohideButton" = true;
        "browser.download.manager.addToRecentDocs" = false;
        "browser.download.open_pdf_attachments_inline" = true;
        # "browser.download.start_downloads_in_tmp_dir" = false;
        # "browser.download.useDownloadDir" = true;
        "browser.formfill.enable" = false;
        "browser.framerate.idle" = true;
        "browser.ml.chat.enabled" = false;
        "browser.ml.chat.menu" = false;
        "browser.ml.enable" = false;
        "browser.ml.linkPreview.enabled" = false;
        "browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons" = false;
        "browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features" = false;
        "browser.newtabpage.activity-stream.default.sites" = "";
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
        "browser.newtabpage.activity-stream.newtabWallpapers.user.enabled" = true;
        "browser.newtabpage.activity-stream.newtabWallpapers.wallpaper" = "firefox-g-dark";
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredCheckboxes" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
        "browser.places.speculativeConnect.enabled" = false;
        "browser.preferences.moreFromMozilla" = false;
        "browser.privatebrowsing.forceMediaMemoryCache" = true;
        "browser.privateWindowSeparation.enabled" = false;
        "browser.profiles.enabled" = true;
        "browser.safebrowsing.downloads.remote.enabled" = false;
        "browser.search.separatePrivateDefault.ui.enabled" = true;
        "browser.search.suggest.enabled" = true;
        "browser.search.update" = false;
        "browser.sessionstore.interval" = 60000;
        "browser.shell.checkDefaultBrowser" = false;
        "browser.startup.homepage_override.mstone" = "ignore";
        "browser.tabs.crashReporting.sendReport" = false;
        "browser.tabs.fadeOutUnloadedTabs" = true;
        "browser.tabs.groups.smart.enabled" = false;
        "browser.tabs.hoverPreview.enabled" = true;
        "browser.tabs.inTitlebar" = if pkgs.stdenv.hostPlatform.isLinux then 0 else 1;
        "browser.tabs.unloadOnLowMemory" = true;
        "browser.tabs.warnOnClose" = true;
        "browser.uiCustomization.state" = builtins.toJSON {
          placements = {
            widget-overflow-fixed-list = [ ];
            unified-extensions-area = [
              "_446900e4-71c2-419f-a6a7-df9c091e268b_-browser-action" # bitwarden
              "ublock0_raymondhill_net-browser-action"
              "_7a7a4a92-a2a0-41d1-9fd7-1e92480d612d_-browser-action" # stylus
              "addon_darkreader_org-browser-action"
              "sponsorblocker_ajay_app-browser-action"
            ];
            nav-bar = [
              "home-button"
              "back-button"
              "forward-button"
              "customizableui-special-spring1"
              "vertical-spacer"
              "urlbar-container"
              "customizableui-special-spring2"
              "unified-extensions-button"
            ];
            toolbar-menubar = [ "menubar-items" ];
            TabsToolbar = [ "tabbrowser-tabs" ];
            vertical-tabs = [ ];
            PersonalToolbar = [
              "import-button"
              "personal-bookmarks"
            ];
            zen-sidebar-top-buttons = [ ];
            zen-sidebar-foot-buttons = [
              "downloads-button"
              "zen-workspaces-button"
              "zen-create-new-button"
            ];
          };
          seen = [
            "developer-button"
            "screenshot-button"
            "_446900e4-71c2-419f-a6a7-df9c091e268b_-browser-action" # bitwarden
            "ublock0_raymondhill_net-browser-action"
            "_7a7a4a92-a2a0-41d1-9fd7-1e92480d612d_-browser-action" # stylus
            "addon_darkreader_org-browser-action"
            "sponsorblocker_ajay_app-browser-action"
          ];
          dirtyAreaCache = [
            "nav-bar"
            "vertical-tabs"
            "zen-sidebar-foot-buttons"
            "PersonalToolbar"
            "toolbar-menubar"
            "TabsToolbar"
            "zen-sidebar-top-buttons"
            "unified-extensions-area"
          ];
          currentVersion = 23;
          newElementCount = 4;
        };
        "browser.uitour.enabled" = false;
        "browser.urlbar.groupLabels.enabled" = false;
        "browser.urlbar.quicksuggest.enabled" = false;
        "browser.urlbar.speculativeConnect.enabled" = false;
        "browser.urlbar.suggest.clipboard" = false;
        "browser.urlbar.suggest.searches" = false;
        "browser.urlbar.trending.featureGate" = false;
        "browser.urlbar.trimHttps" = true;
        "browser.urlbar.trimURLs" = true;
        "browser.urlbar.untrimOnUserInteraction.featureGate" = true;
        "browser.xul.error_pages.expert_bad_cert" = true;
        "content.notify.interval" = 100000;
        "datareporting.healthreport.uploadEnabled" = false;
        "datareporting.policy.dataSubmissionEnabled" = false;
        "datareporting.usage.uploadEnabled" = false;
        "devtools.chrome.enabled" = false;
        "devtools.editor.keymap" = "jim";
        "devtools.theme" = "dark";
        "dom.security.https_only_mode" = true;
        "dom.security.https_only_mode_error_page_user_suggestions" = true;
        "editor.truncate_user_pastes" = false;
        "extensions.enabledScopes" = 5;
        "extensions.getAddons.cache.enabled" = false;
        "extensions.getAddons.showPane" = false;
        "extensions.htmlaboutaddons.recommendations.enabled" = false;
        "findbar.highlightAll" = true;
        "font.name.monospace.x-western" = config.pixel.style.fonts.mono-nerd;
        "font.name.sans-serif.x-western" = config.pixel.style.fonts.name;
        "font.name.serif.x-western" = config.pixel.style.fonts.name;
        "full-screen-api.transition-duration.enter" = "0 0";
        "full-screen-api.transition-duration.leave" = "0 0";
        "full-screen-api.warning.timeout" = 0;
        "general.smoothScroll.currentVelocityWeighting" = "0.15";
        "general.smoothScroll.mouseWheel.durationMinMS" = 80;
        "general.smoothScroll.msdPhysics.continuousMotionMaxDeltaMS" = 12;
        "general.smoothScroll.msdPhysics.enabled" = true;
        "general.smoothScroll.msdPhysics.motionBeginSpringConstant" = 600;
        "general.smoothScroll.msdPhysics.regularSpringConstant" = 650;
        "general.smoothScroll.msdPhysics.slowdownMinDeltaMS" = 25;
        "general.smoothScroll.msdPhysics.slowdownSpringConstant" = 250;
        "general.smoothScroll.stopDecelerationWeighting" = "0.6";
        "geo.provider.network.url" = "https://beacondb.net/v1/geolocate";
        "gfx.canvas.accelerated.cache-size" = 512;
        "gfx.content.skia-font-cache-size" = 20;
        "gfx.webrender.all" = true;
        "identity.fxaccounts.account.device.name" = "${osConfig.networking.hostName}";
        "image.mem.decode_bytes_at_a_time" = 32768;
        "intl.regional_prefs.use_os_locales" = true;
        "layers.acceleration.force-enabled" = true;
        "media.cache_readahead_limit" = 3600;
        "media.cache_resume_threshold" = 1800;
        "media.ffmpeg.vaapi.enabled" = pkgs.stdenv.hostPlatform.isLinux;
        "media.ffvpx.enabled" = false;
        "media.hardware-video-decoding.force-enabled" = true;
        "media.memory_cache_max_size" = 65536;
        "media.rdd-vpx.enabled" = false;
        "media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled" = true;
        "mousewheel.default.delta_multiplier_y" = 200;
        "mousewheel.min_line_scroll_amount" = 10;
        "network.IDN_show_punycode" = true;
        "network.auth.subresource-http-auth-allow" = 1;
        "network.buffer.cache.count" = 48;
        "network.buffer.cache.size" = 65535;
        "network.dns.disablePrefetch" = true;
        "network.dns.disablePrefetchFromHTTPS" = true;
        "network.dnsCacheExpiration" = 3600;
        "network.http.max-connections" = 1800;
        "network.http.max-persistent-connections-per-server" = 10;
        "network.http.max-urgent-start-excessive-connections-per-host" = 5;
        "network.http.referer.XOriginTrimmingPolicy" = 2;
        "network.http.request.max-start-delay" = 5;
        "network.http.speculative-parallel-limit" = 0;
        "network.prefetch-next" = false;
        "network.trr.mode" = if config.pixel.profiles.laptop.enable then 2 else 5;
        "nimbus.rollouts.enabled" = false;
        "pdfjs.enableScripting" = false;
        "permissions.default.desktop-notification" = 2;
        "permissions.default.geo" = 2;
        "permissions.manager.defaultsUrl" = "";
        "privacy.antitracking.isolateContentScriptResources" = true;
        "privacy.clearHistory.formdata" = true;
        "privacy.globalprivacycontrol.enabled" = true;
        "privacy.history.custom" = true;
        "privacy.userContext.newTabContainerOnLeftClick.enabled" = true;
        "security.OCSP.enabled" = 0;
        "security.csp.reporting.enabled" = false;
        "security.ssl.treat_unsafe_negotiation_as_broken" = true;
        "security.tls.enable_0rtt_data" = false;
        "signon.autofillForms" = false;
        "signon.formlessCapture.enabled" = false;
        "signon.privateBrowsingCapture.enabled" = false;
        "signon.rememberSignons" = false;
        "toolkit.coverage.endpoint.base" = "";
        "toolkit.coverage.opt-out" = true;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "toolkit.tabbox.switchByScrolling" = false;
        "ui.key.menuAccessKey" = 0;
        "widget.dmabuf.force-enabled" = true;
        "zen.glance.activation-method" = "shift";
        "zen.tabs.ctrl-tab.ignore-pending-tabs" = true;
        "zen.tabs.vertical.right-side" = true;
        "zen.theme.content-element-separation" = 0;
        "zen.view.compact.enable-at-startup" = true;
        "zen.view.compact.hide-toolbar" = true;
        "zen.view.show-newtab-button-top" = false;
        "zen.view.use-single-toolbar" = false;
        "zen.welcome-screen.seen" = true;
        "zen.workspaces.continue-where-left-off" = true;
        "zen.workspaces.force-container-workspace" = true;
      };

      keyboardShortcuts = [
        {
          id = "zen-workspace-switch-1";
          key = "1";
          modifiers.control = true;
        }
        {
          id = "zen-workspace-switch-2";
          key = "2";
          modifiers.control = true;
        }
        {
          id = "zen-workspace-switch-3";
          key = "3";
          modifiers.control = true;
        }
        {
          id = "zen-workspace-switch-4";
          key = "4";
          modifiers.control = true;
        }
      ];
    };
  };
}
