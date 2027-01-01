{ lib, ... }:

{
  services.radarr = {
    enable = true;
    openFirewall = false;
  };
  services.sonarr = {
    enable = true;
    openFirewall = false;
  };

  # Let both write to the video folders, and keep their files
  # readable and writable by the users group (Jellyfin, Nextcloud, you)
  users.users.radarr.extraGroups = [ "users" ];
  users.users.sonarr.extraGroups = [ "users" ];
  systemd.services.radarr = {
    unitConfig.RequiresMountsFor = "/srv/media";
    serviceConfig.UMask = "0002";
  };
  systemd.services.sonarr = {
    unitConfig.RequiresMountsFor = "/srv/media";
    serviceConfig.UMask = "0002";
  };

  # https://z-optiplex.taila51bb9.ts.net:8446  Radarr
  # https://z-optiplex.taila51bb9.ts.net:8447  Sonarr
  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=8446 http://127.0.0.1:7878
    tailscale serve --bg --https=8447 http://127.0.0.1:8989
  '';
}
