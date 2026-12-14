{config, osConfig, inputs, lib, pkgs, ...}:

{
  imports = [
    inputs.end4nix.homeModules.default
    ./end4/settings.nix
  ];

  programs.end4 = {
    enable = osConfig.desktop == "end4";
    declarative = true;
    force = true;
  };
}
