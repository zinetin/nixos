{osConfig, lib, inputs, pkgs, ...}:

let
  # Plasma and end4 bring their own Qt theming (end4 links its own ~/.config/Kvantum)
  ownQtTheme = lib.elem osConfig.desktop [ "plasma" "end4" ];
in
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
  ];

  home.packages = with pkgs; [
    papirus-icon-theme
  ];

  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "mocha";
    accent = "mauve";
    kvantum.enable = !ownQtTheme;
  };
  
  qt = lib.mkIf (!ownQtTheme) {
    enable = true;
    platformTheme.name = "qt5ct";
    style.name = "kvantum";
  };
}
