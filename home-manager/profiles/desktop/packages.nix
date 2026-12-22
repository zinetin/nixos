{config, pkgs, inputs, ...}:

{
  imports = [
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
  ];

  home.packages = with pkgs; [
    anki
    bluetui
    chromium
    discord
    feishin
    feh
    mupdf
    gedit
    kdePackages.dolphin
    kitty
    krita
    libreoffice-qt-stable
    libnotify
    moonlight-qt
    nicotine-plus
    noisetorch
    obsidian
    (olympus.override { celesteWrapper = "steam-run"; })
    osu-lazer-bin
    pavucontrol
    prismlauncher
    proton-vpn
    puddletag
    pulseaudio
    q4wine
    qbittorrent
    r2modman
    reaper
    shotcut
    steam
    wl-clipboard

    (callPackage ../../../pkgs/monochrome.tf.nix {})
  ];

  programs = {
    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-pipewire-audio-capture
      ];
    };

    craftapps = {
      enable = true;
      enableAll = true;
      apps.figcraft.enable = false;
      apps.cadcraft.enable = false;
    };
  };

  services.flatpak.packages = [
    "org.vinegarhq.Sober"
    "com.jaquadro.NBTExplorer"
  ];

  # Default applications to open stuff

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "zen-beta.desktop";
      "x-scheme-handler/http" = "zen-beta.desktop";
      "x-scheme-handler/https" = "zen-beta.desktop";
    };
  }; 
}
