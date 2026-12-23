{ config, lib, pkgs, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  imports =
    [
      ./hardware-configuration.nix

      ../../profiles/desktop/configuration.nix
      ../../common/modules/llama.cpp.nix
      ../../common/modules/ollama.nix
      ../../common/modules/sunshine.nix
      ../../common/modules/vms.nix
    ];

  boot.loader = {
    efi.efiSysMountPoint = "/boot/efi";
  };

  networking.hostName = "z-nitro"; # Define your hostname.

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  #ooga booga special thingy that you SHOULN'T CHANGE UNLESS YOU NEED TO
  system.stateVersion = "26.05"; # Did you read the comment?
}

