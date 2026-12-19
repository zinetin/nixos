{config, inputs, pkgs, ...}:

{
  environment.systemPackages = with pkgs; [
    anydesk
    handbreak
    hyprland
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.kio-fuse
    kdePackages.kio-extras
    kdePackages.kimageformats
    kdePackages.kservice
    kdePackages.ffmpegthumbs
    kdePackages.qt6ct
    kdePackages.qtstyleplugin-kvantum
    kdePackages.qtsvg
    libsForQt5.qtstyleplugin-kvantum
    ly
<<<<<<< Updated upstream
    mpv
=======
    makemkv
>>>>>>> Stashed changes
    os-prober
    pulseaudio
    qt6.qtmultimedia
    spice-gtk 
    udisks2
    vial
    wineWow64Packages.stable
    winetricks
  ];

  fonts.packages = with pkgs; [
    poppins
  ];

  programs = {
    appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs = pkgs: [
          pkgs.libepoxy
          pkgs.mpv
        ];
      };
    };

    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
    };
  };
}
