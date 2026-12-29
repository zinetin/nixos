{config, osConfig, inputs, lib, pkgs, ...}:

let
  wallpapers = inputs.wallpapers.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
  ];

  programs.end4 = {
    settings = lib.recursiveUpdate (lib.importJSON ./end4-config.json) {
      background = {
        wallpaperPath = "${wallpapers}/paint-skyline.webp";
        widgets.weather.enable = true;
      };
      bar = {
        vertical = true;
        bottom = false;
        cornerstyle = 1;
        weather = {
          enable = true;
          enableGPS = false;              # don't use your real location
          city = "52.6299666,-1.0473563";
          useUSCS = false;                # °C and km/h rather than °F
          fetchInterval = 10;             # minutes between updates
        };
      };

      lock.launchOnStartup = true;
    };

    extraConfigFiles = lib.mapAttrs'
      (name: _: lib.nameValuePair "hypr/custom/${name}" (./hypr + "/${name}"))
      (builtins.readDir ./hypr)
      // {
        "hypr/hypridle.conf" = ./hypridle.conf;
      };
  };
}
