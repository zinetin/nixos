{config, inputs, lib, pkgs, ...}:

{
  # Import other files in common to keep root.nix clean
  imports = 
  [
    ../../common/configuration.nix

    ./users.nix
  ];

  wsl.enable = true;
  wsl.defaultUser = "szintrin";

  zramSwap.enable = lib.mkForce false;
}
