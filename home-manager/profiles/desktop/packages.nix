{config, pkgs, inputs, ...}:

let
  themedJar = pkgs.requireFile {
    name = "bitwig.jar";
    url = "theme";
    hash = "sha256-iORmrNcxdp18Bl42JwrHLxqze5wmE9yZWkK4+tufhrY=";
  };

  bitwig-studio = pkgs.bitwig-studio6.overrideAttrs (old: {
    version = "6.1";
    src = pkgs.fetchurl {
      name = "bitwig-studio-6.1.deb";
      url = "https://www.bitwig.com/dl/Bitwig%20Studio/6.1/installer_linux";
      hash = "sha256-dJbwn8JNHuSZ/lKQV4zoSbbthDdHl4J7hhmOZ5AdA2M=";
    };

    postInstall = (old.postInstall or "") + ''
      jar="$out/libexec/bin/bitwig.jar"
      [ -f "$jar" ] || { echo "bitwig.jar not found at $jar"; exit 1; }
      rm "$jar"
      install -m644 ${themedJar} "$jar"
    '';
  });
in
{
  imports = [
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
  ];

  home.packages = with pkgs; [
    anki
    bitwig-studio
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
