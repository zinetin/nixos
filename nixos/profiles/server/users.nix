{config, pkgs, ...}:

{
  home-manager = {
    sharedModules = [ ../../../home-manager/profiles/server/home.nix ];
  };
}
