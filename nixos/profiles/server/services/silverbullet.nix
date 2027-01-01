{ lib, ... }:

{
  # Logins are kept in SilverBullet's own data folder, so none are set here.
  services.silverbullet = {
    enable = true;
    listenAddress = "127.0.0.1";
    listenPort = 3000;
  };

  services.caddy.virtualHosts = {
    "http://silverbullet.zinetin.me".extraConfig = ''
      reverse_proxy 127.0.0.1:3000 {
        header_up X-Forwarded-Proto https
      }
    '';
    "http://notes.zinetin.me".extraConfig = ''
      redir https://silverbullet.zinetin.me{uri} permanent
    '';
  };

  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=8449 http://127.0.0.1:3000
  '';

}
