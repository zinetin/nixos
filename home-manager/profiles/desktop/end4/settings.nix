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
      };

      lock.launchOnStartup = true;
    };

    extraConfigFiles = lib.mapAttrs'
      (name: _: lib.nameValuePair "hypr/custom/${name}" (./hypr + "/${name}"))
      (builtins.readDir ./hypr);
      // {
        "hypr/hypridle.conf" = ./hypridle.conf;
      };
  };
}
