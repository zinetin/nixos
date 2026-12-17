{config, inputs, pkgs, ...}:

{
  home-manager = {
    sharedModules = [
      inputs.plasma-manager.homeModules.plasma-manager
      inputs.craftapps.homeManagerModules.default
      ../../../home-manager/profiles/desktop/home.nix
    ];
  };
}
