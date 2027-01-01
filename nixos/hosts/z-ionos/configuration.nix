{ modulesPath, ... }:

{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")

    ./backup.nix
    ./disk.nix
    ./hardware-configuration.nix
    ./services.nix

    ../../profiles/server/configuration.nix
  ];

  networking.hostName = "z-ionos";

  systemd.tmpfiles.rules = [ "d /var/lib/secrets 0700 root root -" ];

  networking.useNetworkd = true;
  networking.useDHCP = false;

  systemd.network.networks."10-wan" = {
    matchConfig.Name = "en*";
    networkConfig.DHCP = "yes";
  };

  boot.loader.grub.enable = true; # disko sets the device

  system.stateVersion = "27.05";
}
