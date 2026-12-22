{ lib, pkgs, ... }:

let
  domain = "cloud.zinetin.me";

  tailscaleDomain = "z-ionos.taila51bb9.ts.net";
in
{
  services.nextcloud = {
    enable = true;
    hostName = domain;
    https = true;

    # Set by hand so that major upgrades (35 -> 36) only happen when you choose.
    package = pkgs.nextcloud35;

    database.createLocally = true;
    config.dbtype = "pgsql";
    configureRedis = true;

    settings = {
      # cloud.zinetin.me is added automatically.
      trusted_domains = [ tailscaleDomain ];
      trusted_proxies = [ "127.0.0.1" ];
      overwriteprotocol = "https";
      default_phone_region = "GB";

      # Cloudflare's free plan rejects uploads over 100MB, so send 50MB pieces.
      "files.chunked_upload.max_size" = 50 * 1000 * 1000;
    };
  };

  # Nextcloud uses nginx. Caddy already has port 80, so nginx goes behind it.
  services.nginx.virtualHosts.${domain}.listen = [
    {
      addr = "127.0.0.1";
      port = 8081;
    }
  ];

  # Public access through Cloudflare. The Tailscale address is in tailscale.nix.
  services.caddy.virtualHosts."http://${domain}".extraConfig = ''
    reverse_proxy 127.0.0.1:8081
  '';

  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=443 http://127.0.0.1:8081
  '';
} 
