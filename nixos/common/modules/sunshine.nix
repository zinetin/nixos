{ config, lib, ... }:

{
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;    # needed to capture the screen on Wayland
    openFirewall = false;  # Tailscale only, below
  };

  services.displayManager = lib.mkIf (config.desktop == "end4") {
    autoLogin = {
      enable = true;
      user = "szintrin";
    };
    defaultSession = "hyprland";   # the name from step 1
  };

  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [ 47984 47989 47990 48010 ];
    allowedUDPPortRanges = [ { from = 47998; to = 48010; } ];
  };

  # Closing the lid doesn't suspend while plugged in, so streaming keeps working.
  # On battery it still suspends.
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked        = "ignore";
    HandleLidSwitch              = "suspend";
  };
}
