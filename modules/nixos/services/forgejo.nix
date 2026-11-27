{
  lib,
  self,
  pkgs,
  config,
  options,
  ...
}:

let
  inherit (lib.modules)
    mkIf
    mkForce
    ;
  inherit (self.lib) mkSecret journalJail mkService;

  socket = "http://unix:${config.services.forgejo.settings.server.HTTP_ADDR}";
  rdomain = config.networking.domain;

  cfg = config.pixel.services.forgejo;

  t = self.lib.theme;
in

{
  imports = [
    (mkService "forgejo" {
      port = 3011;
      domain = "git.${rdomain}";
    })
  ];

  config = mkIf cfg.enable {
    sops.secrets = {
      forgejo-mail-id = mkSecret {
        file = "forgejo";
        key = "id";
        owner = "forgejo";
        group = "forgejo";
      };
      forgejo-mail-passwd = mkSecret {
        file = "forgejo";
        key = "passwd";
        owner = "forgejo";
        group = "forgejo";
      };
    };

    services = {
      fail2ban.jails.forgejo = journalJail "forgejo" [
        ''^.*Failed authentication attempt for .* from <ADDR>(?::\d+)?:''
        ''^.*router: completed \S+ \S+ for <ADDR>:\d+, 401 Unauthorized''
      ] { maxretry = 10; };

      forgejo = {
        enable = true;
        package = pkgs.forgejo;
        lfs.enable = true;

        secrets.mailer = {
          USER = config.sops.secrets.forgejo-mail-id.path;
          PASSWD = config.sops.secrets.forgejo-mail-passwd.path;
        };

        settings = {
          federation.ENABLED = true;

          server = {
            PROTOCOL = "http";
            ROOT_URL = "https://${cfg.domain}";
            HTTP_PORT = cfg.port;
            DOMAIN = cfg.domain;

            START_SSH_SERVER = false;
            # BUILTIN_SSH_SERVER_USER = "git";
            # LANDING_PAGE = "/explore/repos";

            SSH_CREATE_AUTHORIZED_KEYS_FILE = true;
            SSH_PORT = lib.lists.head config.services.openssh.ports;

            OFFLINE_MODE = false;
          };

          api.ENABLE_SWAGGER = false;

          # the fail2ban jail bans on the 401s in these
          log.LOGGER_ROUTER_MODE = ",";

          DEFAULT.APP_NAME = "Forgejo";
          attachment.ALLOWED_TYPES = "*/*";

          # ui = {
          #   DEFAULT_THEME = mkForce "oledpuccin";
          #   THEMES = mkForce "oledpuccin,catppuccin-macchiato-lavender,forgejo-auto,forgejo-light,forgejo-dark";
          # };
          #
          "ui.meta" = {
            AUTHOR = "Eden";
            DESCRIPTION = "Self-hosted Forgejo";
            KEYWORDS = "git,self-hosted,gitea,forgejo,azurehound,catppuccin,open-source,nix,nixos";
          };

          actions = {
            ENABLED = false;
            DEFAULT_ACTIONS_URL = "https://code.forgejo.org";
          };

          database = {
            DB_TYPE = mkForce "postgres";
            HOST = "/run/postgresql";
            NAME = "forgejo";
            USER = "forgejo";
            PASSWD = "forgejo";
          };

          cache = {
            ENABLED = true;
            ADAPTER = "redis";
            HOST =
              let
                inherit (config.pixel.services) redis;
              in
              "redis://:forgejo@${redis.host}:${toString redis.port}";
          };

          oauth2_client = {
            ACCOUNT_LINKING = "login";
            USERNAME = "nickname";
            ENABLE_AUTO_REGISTRATION = false;
            REGISTER_EMAIL_CONFIRM = false;
            UPDATE_AVATAR = true;
          };

          service = {
            DISABLE_REGISTRATION = true;
            ALLOW_ONLY_INTERNAL_REGISTRATION = true;
            EMAIL_DOMAIN_ALLOWLIST = "softshell.duckdns.org";
            ALLOW_ONLY_EXTERNAL_REGISTRATION = false;
          };

          session = {
            COOKIE_SECURE = true;
            SESSION_LIFE_TIME = 86400 * 7;
          };

          other = {
            SHOW_FOOTER_VERSION = false;
            SHOW_FOOTER_TEMPLATE_LOAD_TIME = false;
            ENABLE_FEED = false;
          };

          migrations.ALLOWED_DOMAINS = "github.com, *.github.com, gitlab.com, *.gitlab.com";
          packages.ENABLED = false;

          repository = {
            PREFERRED_LICENSES = "MIT,GPL-3.0,GPL-2.0,LGPL-3.0,LGPL-2.1";
            DISABLE_DOWNLOAD_SOURCE_ARCHIVES = true;
          };

          "repository.upload" = {
            FILE_MAX_SIZE = 100;
            MAX_FILES = 10;
          };

          mailer = {
            ENABLED = true;
            PROTOCOL = "smtps";
            SMTP_ADDR = "smtp.gmail.com:465";
          };
        };

        dump.enable = false;
      };

      openssh.settings.UsePAM = mkForce true;

      postgresql = {
        ensureDatabases = [ "forgejo" ];
        ensureUsers = lib.lists.singleton {
          name = "forgejo";
          ensureDBOwnership = true;
        };
      };

      nginx = {
        appendHttpConfig = ''
          limit_req_zone $binary_remote_addr zone=forgejo_heavy:10m rate=30r/m;
        '';

        virtualHosts.${cfg.domain}.locations = {
          "/".proxyPass = socket;

          "~ ^/[^/]+/[^/]+/(blame|commits|compare|raw)/" = {
            proxyPass = socket;
            extraConfig = ''
              limit_req zone=forgejo_heavy burst=20 nodelay;
              limit_req_status 429;
            '';
          };
        };
      };
    };

    networking.firewall.allowedTCPPorts = [
      config.services.forgejo.settings.server.SSH_PORT
    ];

    systemd.services.forgejo = {
      after = [ "postgresql.service" ];
      requires = [ "postgresql.service" ];
    };

    # Theme
    catppuccin = {
      # sources.gitea = mkForce (
      #   pkgs.runCommandLocal "catppuccin-gitea-oledpuccin" { } ''
      #     cp -r ${options.catppuccin.sources.default.gitea} $out
      #     chmod u+w $out
      #     cat > $out/theme-oledpuccin.css <<'EOF'
      #     @import "./theme-catppuccin-mocha-pink.css";
      #
      #     :root {
      #     --color-body: ${t.base};
      #     --color-navbar: ${t.base};
      #     --color-nav-bg: ${t.base};
      #     --color-header-wrapper: ${t.base};
      #     --color-footer: ${t.base};
      #
      #     --color-box-body: ${t.surface};
      #     --color-box-header: ${t.surface};
      #     --color-code-bg: ${t.surface};
      #
      #     --color-box-body-highlight: ${t.surfaceRaised};
      #     --color-button: ${t.surfaceRaised};
      #     --color-card: ${t.surfaceRaised};
      #     --color-input-background: ${t.surfaceRaised};
      #     --color-input-toggle-background: ${t.surfaceRaised};
      #     --color-menu: ${t.surfaceRaised};
      #     --color-secondary-bg: ${t.surfaceRaised};
      #     --color-markup-code-inline: ${t.surfaceRaised};
      #     --color-code-sidebar-bg: ${t.surfaceRaised};
      #     --color-tooltip-bg: ${t.surfaceRaised};
      #
      #     --color-secondary: ${t.border};
      #     --color-timeline: ${t.border};
      #     }
      #     EOF
      #   ''
      # );

      forgejo = {
        enable = true;
        flavor = "macchiato";
        accent = "lavender";
      };
    };
  };
}
