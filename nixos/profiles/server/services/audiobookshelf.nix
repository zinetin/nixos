{ lib, ... }:

{
  services.audiobookshelf = {
    enable = true;
    host = "0.0.0.0";
    port = 13378;

  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 13378 ];

  users.users.audiobookshelf.extraGroups = [ "users" ];

  systemd.services.audiobookshelf.unitConfig.RequiresMountsFor = "/srv/media";

  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=8444 http://127.0.0.1:13378
  '';
}
