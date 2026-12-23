{ lib, ... }:

# libinput 1.33.0 crashes Hyprland in touchpad tap handling.
# Builds 1.33.1 for Hyprland only. Delete this file once nixpkgs
# has 1.33.1 or later.
{
  nixpkgs.overlays = [
    (final: prev:
      let
        libinput' = prev.libinput.overrideAttrs (old: rec {
          version = "1.33.1";
          src = prev.fetchFromGitLab {
            domain = "gitlab.freedesktop.org";
            owner = "libinput";
            repo = "libinput";
            rev = version;
            hash = "sha256-LwAxnx+/nnWavsEXnmYxHkxHukm/wvupmS5enK2ShaA=";
          };
        });
      in {
        aquamarine = prev.aquamarine.override { libinput = libinput'; };
        hyprland = prev.hyprland.override { libinput = libinput'; };
      })
  ];
}
