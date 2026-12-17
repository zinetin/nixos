{inputs, pkgs, ...}:

{
  imports = [ 
    inputs.zen-browser.homeModules.beta
  ];
  
  programs.zen-browser = {
    enable = true;

    setAsDefaultBrowser = true;

    nativeMessagingHosts = [ pkgs.firefoxpwa ];

    policies = {
      DisableTelemetry = true;
      DisablePocket = true;

      ExtensionSettings = let
        mkExt = shortId: guid: {
          name = guid;
          value = {
            install_url = "https://addons.mozilla.org/en-US/firefox/downloads/latest/${shortId}/latest.xpi";
            installation_mode = "normal_installed";
          };
        };
      in builtins.listToAttrs [
        (mkExt "ublock-origin" "uBlock0@raymondhill.net")
        (mkExt "darkreader" "addon@darkreader.org")
        (mkExt "youtube-recommended-videos" "myallychou@gmail.com")
        (mkExt "libredirect" "7esoorv3@alefvanoon.anonaddy.me")
        (mkExt "amazon-unsponsor" "{114cc90b-5540-48c1-9009-4090ed2be9fb}")
        (mkExt "videospeed" "{7be2ba16-0f1e-4d93-9ebc-5164397477a9}")
        (mkExt "offline-qr-code-generator" "offline-qr-code@rugk.github.io")
        (mkExt "istilldontcareaboutcookies" "idcac-pub@guus.ninja")
        (mkExt "" "")
      ];
    };

    profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;

      spacesForce = true;
      spaces = {
        "Default" = {
          position = 1000;

          theme = {
            type = "gradient";
            colors = [
              {
                red = 020;
                green = 020;
                blue = 020;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 50;
              }
            ];
            opacity = 1.0;
            texture = 0.0;
          };
        };
      };

      pins = {
        Blank = {
          url = "about:blank";
          isEssential = true;
          position = 101;
        };

        Monochrome = {
          url = "https://monochrome.tf";
          isEssential = true;
          position = 102;
        };

        Whatsapp = {
          url = "https://web.whatsapp.com";
          isEssential = true;
          position = 103;
        };

        Silverbullet = {
          url = "https://silverbullet.zinetin.me";
          isEssential = true;
          position = 104;
        };

        Claude = {
          url = "https://claude.ai/new";
          isEssential = true;
          position = 105;
        };

        ProtonMail = {
          url = "https://mail.proton.me/u/1/inbox";
          isEssential = true;
          position = 106;
        };
      };

      settings = {
        "extensions.autoDisableScopes" = 0;
        "extensions.pocket.enabled" = false;
      };
    };
  };

  home.packages = [ pkgs.firefoxpwa ];
}
