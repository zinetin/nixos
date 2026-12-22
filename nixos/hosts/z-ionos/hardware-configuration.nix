{ lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  swapDevices = [
    { device = "/var/lib/swapfile"; size = 4096; }
  ];
}
