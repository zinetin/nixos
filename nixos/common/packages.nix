{config, pkgs, system, inputs, ...}:

{
  # Programs
  environment.systemPackages = with pkgs; [
    bash
    bridge-utils
    curl
    dnsmasq
    ffmpeg
    fish
    gcc
    git
    htop
    iptables
    meson
    ncdu
    neovim 
    ninja
    openssl
    p7zip
    pkg-config
    python3
    rclone
    rsync
    rustc
    unzip
    wget
  ];

  programs = {
    fish.enable = true;
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        libxi libxtst libxrender libx11
        libxcursor libxrandr libxxf86vm
        libGL openal libpulseaudio alsa-lib udev

        freetype fontconfig zlib
      ];
    };

    fuse = {
      enable = true;
      userAllowOther = true;
    };


  };

}
