{config, lib, pkgs, ...}:

{
  security.sudo.wheelNeedsPassword = lib.mkForce true;

  home-manager = {
    sharedModules = [ ../../../home-manager/profiles/server/home.nix ];
  };
}
