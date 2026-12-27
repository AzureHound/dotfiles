{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;
in

{
  programs.qutebrowser = {
    loadAutoconfig = true;

    greasemonkey = [
      (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/tumpio/gmscripts/master/Endless_Google/egoogle.user.js";
        hash = "sha256-LgHaZkq+VLYczlAqd+0Pe+mP11z3R35833CADoOI5NI=";
      })

      (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/erkserkserks/h264ify/master/src/inject/inject.js";
        hash = "sha256-TK7qlWQPreV4CjFxpS519sbZZ2Dw647XtUo+Kzlq13I=";
      })

      (pkgs.fetchurl {
        url = "https://codeberg.org/mthsk/userscripts/raw/branch/master/simple-sponsor-skipper/simple-sponsor-skipper.user.js";
        hash = "sha256-c2MZucKlbfdvxaxxAqICc32p/KxgI4iM/d9zKCJOynQ=";
      })
    ];

    quickmarks = {
      startpage = "file://${config.home.homeDirectory}/Developer/Startpage/index.html";
      aw = "https://wiki.archlinux.org/";
      apkg = "https://archlinux.org/packages/";
      gh = "https://github.com/";
      yt = "https://youtube.com/";
    };

    searchEngines = {
      DEFAULT = "https://duckduckgo.com/?q={}";
    };

    settings = {
      # url.start_pages = [ "file://${config.home.homeDirectory}/Developer/Startpage/index.html" ];

      colors.webpage.darkmode = {
        enabled = true;
        policy.images = "never";
        algorithm = "lightness-cielab";
      };

      fonts = {
        default_size = "12pt";
        default_family = config.pixel.style.fonts.mono-nerd;
        downloads = "12pt ${config.pixel.style.fonts.mono-nerd}";
        completion.entry = "12pt ${config.pixel.style.fonts.mono-nerd}";
        messages.info = "12pt ${config.pixel.style.fonts.mono-nerd}";
        messages.error = "12pt ${config.pixel.style.fonts.mono-nerd}";
        messages.warning = "12pt ${config.pixel.style.fonts.mono-nerd}";
        prompts = "12pt ${config.pixel.style.fonts.mono-nerd}";
        statusbar = "12pt ${config.pixel.style.fonts.mono-nerd}";
        web.family = {
          sans_serif = config.pixel.style.fonts.name;
          serif = config.pixel.style.fonts.name;
          fixed = config.pixel.style.fonts.mono-nerd;
        };
      };

      content = {
        user_stylesheets = [ "${config.xdg.configHome}/qutebrowser/styles/fonts.css" ];

        desktop_capture = true;
        # window.transparent = true;

        blocking.enabled = true;

        webgl = false;
        geolocation = false;
        cookies.store = true;
        canvas_reading = false;
        cookies.accept = "all";
        private_browsing = false;
        webrtc_ip_handling_policy = "default-public-interface-only";
      };

      auto_save.session = true;

      completion = {
        shrink = true;
        open_categories = [
          "searchengines"
          "quickmarks"
          "bookmarks"
          "history"
          "filesystem"
        ];
      };

      tabs = {
        show = "never";
        indicator.width = 0;
        title.format = "{audio}{current_title}";
      };

      statusbar.show = "in-mode";

      scrolling = {
        bar = "when-searching";
        smooth = false;
      };
    };

    extraConfig = ''
      c.tabs.padding = {"top": 2, "bottom": 3, "left": 6, "right": 6}
    '';
  };

  xdg.configFile = mkIf config.programs.qutebrowser.enable {
    "qutebrowser/styles/fonts.css".text = ''
      * {
        font-family: "${config.pixel.style.fonts.name}" !important;
      }

      code,
      pre,
      tt,
      kbd,
      samp {
        font-family: "${config.pixel.style.fonts.mono-nerd}" !important;
      }
    '';
  };
}
