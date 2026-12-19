{ ... }:

{
  # The Cloudflare dashboard probably still sends traffic to http://caddy:80,
  # which was the container's name. This keeps that address working.
  networking.hosts."127.0.0.1" = [ "caddy" ];

  services.caddy = {
    enable = true;

    # Cloudflare handles HTTPS, and only cloudflared (on this machine) connects.
    globalConfig = ''
      auto_https off
      default_bind 127.0.0.1
      servers {
        trusted_proxies static 127.0.0.1/32
      }
    '';

    virtualHosts = {
      "http://notes.zinetin.me".extraConfig = ''
        redir https://silverbullet.zinetin.me{uri} permanent
      '';
    };
  };
}
