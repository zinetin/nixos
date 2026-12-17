{config, lib, pkgs, ...}:

{
  imports = [
    ./appearance.nix
    ./cosmic.nix
    ./desktop-env.nix
    ./end4.nix
    ./flatpak.nix
    ./packages.nix
    ./plasma.nix
    ./services.nix
    ./spicetify.nix
    ./zen.nix
  ];

  home.activation = {
    kbuildsycoca = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      XDG_MENU_PREFIX=plasma- ${pkgs.kdePackages.kservice}/bin/kbuildsycoca6 --noincremental || true
      '';
  };

}
