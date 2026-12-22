{pkgs, ... }:

{
  imports = 
  [
    ../../common/configuration.nix

    ./packages.nix
    ./services.nix
    ./users.nix
    ./common/configuration.nix
  ];

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
}
