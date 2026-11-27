{
  lib,
  self,
  pkgs,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;
  inherit (self.lib) mkSecret mkService;

  rdomain = config.networking.domain;

  cfg = config.pixel.services.immich;
in

{
  imports = [
    (mkService "immich" {
      port = 3007;
      domain = "photos.${rdomain}";
      machineLearningPort = 3003;
    })
  ];

  config = mkIf cfg.enable {
    sops.secrets = {
      immich-clientid = mkSecret {
        file = "immich";
        key = "clientid";
        owner = "immich";
        group = "immich";
      };
    };

    users.users.immich.extraGroups = [
      "render"
      "video"
    ];

    services = {
      immich = {
        enable = true;
        inherit (cfg) port host;

        package = pkgs.pkgsCuda.immich;

        accelerationDevices = null;

        machine-learning.environment = {
          DEVICE = "cuda";
          # opt in to the optimised models, ignored before immich 3.3
          MACHINE_LEARNING_MODEL_REVISION = "v2";
        };

        settings = {
          backup = {
            database = {
              enabled = true;
              cronExpression = "0 02 * * *";
              keepLastAmount = 14;
            };
          };
          ffmpeg = {
            accel = "disabled";
            accelDecode = true;
            acceptedAudioCodecs = [
              "aac"
              "mp3"
              "opus"
            ];
            acceptedContainers = [
              "mov"
              "ogg"
              "webm"
            ];
            acceptedVideoCodecs = [
              "h264"
            ];
            bframes = -1;
            cqMode = "auto";
            crf = 23;
            gopSize = 0;
            maxBitrate = "0";
            preferredHwDevice = "auto";
            preset = "ultrafast";
            refs = 0;
            targetAudioCodec = "aac";
            targetResolution = "720";
            targetVideoCodec = "h264";
            temporalAQ = false;
            threads = 0;
            tonemap = "hable";
            transcode = "required";
            twoPass = false;
          };
          image = {
            colorspace = "p3";
            extractEmbedded = false;
            fullsize = {
              enabled = false;
              format = "jpeg";
              quality = 80;
            };
            preview = {
              format = "jpeg";
              quality = 80;
              size = 1440;
            };
            thumbnail = {
              format = "webp";
              quality = 80;
              size = 250;
            };
          };

          job = {
            backgroundTask.concurrency = 5;
            faceDetection.concurrency = 2;
            library.concurrency = 5;
            metadataExtraction.concurrency = 5;
            migration.concurrency = 5;
            notifications.concurrency = 5;
            ocr.concurrency = 1;
            search.concurrency = 5;
            sidecar.concurrency = 5;
            smartSearch.concurrency = 2;
            thumbnailGeneration.concurrency = 3;
            videoConversion.concurrency = 1;
          };

          library = {
            scan = {
              cronExpression = "0 0 * * *";
              enabled = true;
            };
            watch.enabled = false;
          };

          logging = {
            enabled = true;
            level = "log";
          };

          machineLearning = {
            enabled = true;

            availabilityChecks = {
              enabled = true;
              interval = 30000;
              timeout = 2000;
            };

            clip = {
              enabled = true;
              modelName = "ViT-B-32__openai";
            };

            duplicateDetection = {
              enabled = true;
              maxDistance = 0.01;
            };

            facialRecognition = {
              enabled = true;
              maxDistance = 0.5;
              minFaces = 3;
              minScore = 0.7;
              modelName = "buffalo_l";
            };

            ocr = {
              enabled = true;
              maxResolution = 736;
              minDetectionScore = 0.5;
              minRecognitionScore = 0.8;
              modelName = "PP-OCRv6_medium";
            };

            urls = [ "http://127.0.0.1:${toString cfg.machineLearningPort}" ];
          };

          map = {
            enabled = true;
            darkStyle = "https://tiles.immich.cloud/v1/style/dark.json";
            lightStyle = "https://tiles.immich.cloud/v1/style/light.json";
          };

          metadata.faces.import = false;
          newVersionCheck.enabled = false;

          nightlyTasks = {
            clusterNewFaces = true;
            databaseCleanup = true;
            generateMemories = true;
            missingThumbnails = true;
            startTime = "00:00";
            syncQuotaUsage = true;
          };

          notifications.smtp = {
            enabled = false;
            from = "";
            replyTo = "";
            transport = {
              host = "";
              ignoreCert = false;
              password = "";
              port = 587;
              secure = false;
              username = "";
            };
          };

          passwordLogin.enabled = true;
          reverseGeocoding.enabled = true;

          server = {
            externalDomain = "https://${cfg.domain}";
            loginPageMessage = "";
            publicUsers = false;
          };

          storageTemplate = {
            enabled = true;
            hashVerificationEnabled = true;
            template = "{{y}}/{{y}}-{{MM}}-{{dd}}/{{filename}}";
          };

          templates.email = {
            albumInviteTemplate = "";
            albumUpdateTemplate = "";
            welcomeTemplate = "";
          };

          theme.customCss =
            let
              t = self.lib.theme;
            in

            # css
            ''
              :root {
                --immich-dark-primary: ${t.rgb.accent};
                --immich-dark-bg: ${t.rgb.base};
                --immich-dark-fg: ${t.rgb.text};
                --immich-dark-gray: ${t.rgb.surface};
              }

              .dark {
                --immich-ui-light: ${t.base};
                --immich-ui-dark: ${t.text};
                --immich-ui-muted: ${t.textMuted};
                --immich-ui-gray: ${t.surface};
              }
            '';

          trash = {
            days = 30;
            enabled = true;
          };

          user.deleteDelay = 7;
        };
      };

      nginx.virtualHosts.${cfg.domain}.locations."/" = {
        proxyPass = "http://127.0.0.1:${toString cfg.port}";
        proxyWebsockets = true;
        extraConfig = ''
          client_max_body_size 0;
        '';
      };
    };

    networking.firewall.allowedTCPPorts = [ cfg.port ];
  };
}
