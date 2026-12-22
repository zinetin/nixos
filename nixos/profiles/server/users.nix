{config, lib, pkgs, ...}:

let
  keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOhkkem+RS3FQXS8GqgRVn2Hf/P3nAoCekchbM06V1Uf zinetin@z-hp255"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMoXetgB6ICEGzwm1xz5JfqqTSlpPRYEsKjSt5cLua6Z zinetin@phone"
  ];
in
{
  users.users.root.openssh.authorizedKeys.keys = keys;
  users.users.zinetin.openssh.authorizedKeys.keys = keys;

  security.sudo.wheelNeedsPassword = lib.mkForce true;

  home-manager = {
    sharedModules = [ ../../../home-manager/profiles/server/home.nix ];
  };
}
