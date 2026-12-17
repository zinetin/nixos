{pkgs, ... }:

{
  imports = 
  [
    ../../common/configuration.nix

    ./services/default.nix

    ./packages.nix
    ./services.nix
    ./users.nix
  ];

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
}
