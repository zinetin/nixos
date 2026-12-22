{ ... }:

{
  imports = [
    ./disk.nix
    ./hardware-configuration.nix
    ./services.nix

    ../../common/configuration.nix
    ../../profiles/server/configuration.nix
    ../../profiles/server/storage/configuration.nix
  ];

  networking.hostName = "z-optiplex";
  networking.useNetworkd = true;
  networking.useDHCP = false;

  networking.wireless.iwd = {
    enable = true;
    settings.General.EnableNetworkConfiguration = false;
  };

  hardware.enableRedistributableFirmware = true;

  systemd.network.wait-online.anyInterface = true;

  systemd.network.networks."10-lan" = {
    matchConfig.Name = "en*";
    networkConfig.DHCP = "yes";
    dhcpV4Config.RouteMetric = 100;
    ipv6AcceptRAConfig.RouteMetric = 100;
  };

  systemd.network.networks."20-wifi" = {
    matchConfig.Name = "wl*";
    networkConfig.DHCP = "yes";
    dhcpV4Config.RouteMetric = 600;
    ipv6AcceptRAConfig.RouteMetric = 600;
  };
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "27.05";
}
