# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ./gtnh.nix

      ../../profiles/desktop/configuration.nix
    ];

  boot.loader = {
    efi.efiSysMountPoint = "/boot/EFI";
  };

  networking.hostName = "z-hp255"; # Define your hostname.

  #ooga booga special thingy that you SHOULN'T CHANGE UNLESS YOU NEED TO
  system.stateVersion = "26.05"; # Did you read the comment?

  users.users.zinetin.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOhkkem+RS3FQXS8GqgRVn2Hf/P3nAoCekchbM06V1Uf zinetin@z-hp255"
  ];
}

