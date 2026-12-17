{ pkgs, ... }:

let
  keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOhkkem+RS3FQXS8GqgRVn2Hf/P3nAoCekchbM06V1Uf zinetin@z-hp255"
  ];
in
{
  imports = 
  [
    ../../common/configuration.nix

    ./users.nix
  ];

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  programs.fish.enable = true;
  users.users.root.openssh.authorizedKeys.keys = keys;
  users.users.zinetin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = keys;
  };

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };

  environment.systemPackages = with pkgs; [ git rsync ncdu htop ];
}
