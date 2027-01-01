{ ... }:

{
  imports = [
    ./backup.nix
    ./disk.nix
    ./hardware-configuration.nix
    ./libation.nix
    ./services.nix
    ./storage.nix

    ../../profiles/server/configuration.nix
  ];

  networking.hostName = "z-optiplex";
  networking.useNetworkd = true;
  networking.useDHCP = false;

  hardware.enableRedistributableFirmware = true;

  systemd.network.networks."10-lan" = {
    matchConfig.Name = "en*";
    networkConfig.DHCP = "yes";
  };

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
  };
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "27.05";
}
