{config, osConfig, inputs, lib, pkgs, ...}:

let
  wallpapers = inputs.wallpapers.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    inputs.end4.homeModules.default
  ];

  programs.end4 = {
    enable = osConfig.desktop == "end4";
    declarative = true;
    force = true;
    settings = lib.recursiveUpdate (lib.importJSON ./end4-config.json) {
      background = {
        wallpaperPath = "${wallpapers}/paint-skyline.webp";
        background.widgets.weather.enable = true;
      };
      bar = {
        vertical = true;
        bottom = false;
        cornerstyle = 1;
      };
    };
  };
}
