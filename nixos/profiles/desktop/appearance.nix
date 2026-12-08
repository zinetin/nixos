{config, lib, ...}:

{
  environment.sessionVariables = {
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
  };

  qt = {
    enable = true;
    platformTheme = lib.mkIf(config.desktop != "end4") "qt5ct";
  };
}
