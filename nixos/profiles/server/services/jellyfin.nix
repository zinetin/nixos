{ lib, ... }:

{
  services.jellyfin.enable = true;
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8096 ];

  # https://z-optiplex.taila51bb9.ts.net
  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=443 http://127.0.0.1:8096
  '';
}  
