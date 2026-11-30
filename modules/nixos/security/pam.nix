{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (lib.attrsets) genAttrs;
  inherit (lib.modules) mkIf mkMerge;
  inherit (lib.options) mkEnableOption mkOption;
  inherit (lib.types) enum;

  cfg = config.pixel.system.security.u2f;

  services = [
    "login"
    "greetd"
    "tuigreet"
  ];

  u2fServices = [
    "login"
    "greetd"
    "tuigreet"
    "run0"
    "sudo"
  ];

  mkService = {
    gnupg = {
      enable = true;
      noAutostart = true;
      storeOnly = true;
    };
    oo7.enable = true;
  };
in

{
  options.pixel.system.security.u2f = {
    enable = mkEnableOption "U2F authentication with pam_u2f";

    control = mkOption {
      type = enum [
        "required"
        "requisite"
        "sufficient"
        "optional"
      ];
      default = "required";
    };
  };

  config = {
    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;

      pinentryPackage = pkgs.writeShellScriptBin "pinentry-env" ''
        if [ "$PINENTRY_USER_DATA" = "curses" ]; then
          exec ${pkgs.pinentry-curses}/bin/pinentry-curses "$@"
        else
          exec ${pkgs.pinentry-gnome3}/bin/pinentry-gnome3 "$@"
        fi
      '';

      settings = {
        default-cache-ttl = 21600;
        default-cache-ttl-ssh = 21600;
        max-cache-ttl = 64800;
        max-cache-ttl-ssh = 64800;
      };
    };

    security.pam = mkMerge [
      {
        # FIX: "too many files open" errors
        loginLimits = [
          {
            domain = "@wheel";
            item = "nofile";
            type = "soft";
            value = "524288";
          }
          {
            domain = "@wheel";
            item = "nofile";
            type = "hard";
            value = "1048576";
          }
        ];

        services = {
          hyprlock.text = "auth include login";
          quickshell.text = "auth include login";
          swaylock.text = "auth include login";
        };
      }

      (mkIf config.pixel.profiles.graphical.enable {
        services = genAttrs services (_: mkService);
      })

      (mkIf cfg.enable {
        u2f = {
          enable = true;
          inherit (cfg) control;
          settings = {
            cue = true;
          };
        };

        services = genAttrs u2fServices (_: {
          u2f.enable = true;
        });
      })
    ];
  };
}
