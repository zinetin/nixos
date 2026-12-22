{config, pkgs, inputs, ...}:
let
  keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOhkkem+RS3FQXS8GqgRVn2Hf/P3nAoCekchbM06V1Uf zinetin@z-hp255"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMoXetgB6ICEGzwm1xz5JfqqTSlpPRYEsKjSt5cLua6Z zinetin@phone"
  ];
in
{

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {inherit inputs; };
    users.zinetin = import ../../home-manager/users/zinetin/home.nix;
    users.iridium = import ../../home-manager/users/iridium/home.nix;
    sharedModules = [
      ../../home-manager/common/home.nix
    ];
  };

  # No password for sudo
  security.sudo.wheelNeedsPassword = false;

  # Define users
  users.users.zinetin = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "input" "libvirtd" "kvm" "plugdev" "cdrom" ];
    openssh.authorizedKeys.keys = keys;
  };

  users.users.iridium = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "input" ]; # Enable ‘sudo’ for the user.
    openssh.authorizedKeys.keys = keys;
  };

  users.users.root.openssh.authorizedKeys.keys = keys;
}
