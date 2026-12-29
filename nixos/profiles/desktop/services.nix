{config, pkgs, ...}:

{
  security.polkit.enable = true;

  security.rtkit.enable = true;

  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    logind.settings.Login = {
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked        = "ignore";
    };

    gnome.gnome-keyring.enable = true;

    libinput.enable = true;

    printing = {
      enable = true;
      drivers = [ pkgs.epson-escpr2 pkgs.epson-escpr pkgs.cups-filters ];
      listenAddresses = [ "*:631" ]; 
      allowFrom = [ "all" ];
      defaultShared = true;
      browsing = true;
      extraConf = ''
        ServerAlias *
        DefaultEncryption Never
      '';
    };

    udisks2.enable = true;

    blueman.enable = true;

    flatpak = {
      enable = true;
      update.onActivation = true;
    };

    gvfs.enable = true;
    tumbler.enable = true; 

    avahi = {
      enable = true;
      nssmdns4 = true;
      settings.publish = {
        "disable-publishing" = false;
        disable-user-service-publishing = false;
      };
    };
  };
}
