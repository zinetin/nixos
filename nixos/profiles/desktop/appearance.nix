{config, lib, ...}:

{
  environment.sessionVariables = {
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
  };

  environment.variables = {
    GTK_THEME = "Adwaita:dark";
  };

  # Make sure GTK apps use dark theme
  programs.dconf.enable = true;

  qt = {
    enable = true;
    platformTheme = lib.mkIf(config.desktop != "end4") "qt5ct";
  };
}
