{config, pkgs, inputs, ...}:
let
  keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOhkkem+RS3FQXS8GqgRVn2Hf/P3nAoCekchbM06V1Uf szintrin@z-hp255"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMoXetgB6ICEGzwm1xz5JfqqTSlpPRYEsKjSt5cLua6Z szintrin@phone"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIPLYVoy3DViHQWFbk/y5e/K85gQjQQ9rXAe4ibI7L6R szintrin@z-optiplex"
  ];
in
{

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {inherit inputs; };
    users.szintrin = import ../../home-manager/users/szintrin/home.nix;
    users.iridium = import ../../home-manager/users/iridium/home.nix;
    sharedModules = [
      ../../home-manager/common/home.nix
    ];
  };

  # No password for sudo
  security.sudo.wheelNeedsPassword = false;

  # Define users
  users.users.szintrin = {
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
