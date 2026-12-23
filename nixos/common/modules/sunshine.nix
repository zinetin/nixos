{ config, lib, ... }:

{
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;    # needed to capture the screen on Wayland
    openFirewall = false;  # Tailscale only, below

    settings = {
      capture = "wlr";                # capture straight from the GPU; skips the portal
      encoder = "nvenc";              # use the NVIDIA encoder
      origin_web_ui_allowed = "wan";  # allow the settings page over Tailscale
      key_rightalt_to_key_win = "enabled";
    };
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
