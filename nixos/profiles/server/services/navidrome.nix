{ lib, ... }:

{
  services.navidrome = {
    enable = true;
    settings = {
      Address = "0.0.0.0";
      Port = 4533;
      MusicFolder = "/srv/media/music/Current";
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 4533 ];

    # https://z-optiplex.taila51bb9.ts.net:8443
  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=8443 http://127.0.0.1:4533
  '';
}
