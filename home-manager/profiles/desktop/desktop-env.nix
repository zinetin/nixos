{config, osConfig, inputs, pkgs, ...}:

{
  imports = [
    inputs.iridium.homeModules.default
  ];

  programs.iridium = {
    enable = (osConfig.desktop == "iridium");
    # additionalConfig = ./extra.lua;
  };
}
