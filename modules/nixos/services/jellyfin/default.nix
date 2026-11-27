{
  lib,
  pkgs,
  self,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;
  inherit (self.lib) mkService;

  cfg = config.pixel.services.jellyfin;

  branding =
    pkgs.runCommandLocal "jellyfin-branding.xml"
      {
        css = pkgs.replaceVars ./theme.css {
          inherit (self.lib.palette)
            accent
            base
            surface
            overlay
            ;
        };
      }

      ''
        esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' "$1"; }

        cat > $out <<EOF
        <?xml version="1.0" encoding="utf-8"?>
        <BrandingOptions xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">
          <!-- <LoginDisclaimer>$(esc ${./login.html})</LoginDisclaimer> -->
          <CustomCss>$(esc "$css")</CustomCss>
          <SplashscreenEnabled>false</SplashscreenEnabled>
        </BrandingOptions>
        EOF
      '';
in

{
  imports = [
    (mkService "jellyfin" {
      port = 8096;
      host = null;
      domain = "tv.${config.networking.domain}";
    })
  ];

  config = mkIf config.pixel.services.jellyfin.enable {
    services = {
      jellyfin = {
        enable = true;
        dataDir = "/srv/storage/jellyfin";
        group = "media";

        hardwareAcceleration = {
          enable = true;
          type = "nvenc";
          device = "/dev/dri/renderD128";
        };

        transcoding = {
          hardwareDecodingCodecs = {
            h264 = true;
            hevc = true;
            hevc10bit = true;
            hevcRExt10bit = true;
            hevcRExt12bit = true;
            mpeg2 = true;
            vc1 = true;
            vp8 = true;
            vp9 = true;
          };

          hardwareEncodingCodecs.hevc = true;
        };
      };

      nginx.virtualHosts.${cfg.domain}.locations."/".proxyPass = "http://127.0.0.1:${toString cfg.port}";
    };

    networking.firewall = {
      allowedTCPPorts = [
        cfg.port
      ];
      allowedUDPPorts = [
        1900
        7359
      ];
    };

    users.users.jellyfin.extraGroups = [
      "video"
      "render"
    ];

    systemd.services.jellyfin.serviceConfig.ExecStartPre = [
      "${pkgs.coreutils}/bin/install -m 600 ${branding} ${config.services.jellyfin.configDir}/branding.xml"
    ];
  };
}
