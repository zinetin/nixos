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
      "http://navidrome.zinetin.me".extraConfig = ''
        reverse_proxy 127.0.0.1:4533
      '';
      "http://kavita.zinetin.me".extraConfig = ''
        reverse_proxy 127.0.0.1:5000
      '';
      "http://grimmory.zinetin.me".extraConfig = ''
        reverse_proxy 127.0.0.1:6060
      '';
      "http://silverbullet.zinetin.me".extraConfig = ''
        reverse_proxy 127.0.0.1:3000 {
          header_up X-Forwarded-Proto https
        }
      '';
      "http://mealie.zinetin.me".extraConfig = ''
        reverse_proxy 127.0.0.1:9000 {
          header_up X-Forwarded-Proto https
          transport http {
            read_timeout 1m
          }
        }
      '';

      "http://music.zinetin.me".extraConfig = ''
        redir https://navidrome.zinetin.me{uri} permanent
      '';
      "http://books.zinetin.me".extraConfig = ''
        redir https://kavita.zinetin.me{uri} permanent
      '';
      "http://notes.zinetin.me".extraConfig = ''
        redir https://silverbullet.zinetin.me{uri} permanent
      '';
    };
  };
}
