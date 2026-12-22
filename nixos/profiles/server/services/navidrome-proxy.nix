{ ... }:

in
{
  # Navidrome runs on z-optiplex. Cloudflare still arrives here,
  # and Caddy passes it on over Tailscale.
  services.caddy.virtualHosts = {
    "http://navidrome.zinetin.me".extraConfig = ''
      reverse_proxy http://100.83.76.21:4533
    '';
    "http://music.zinetin.me".extraConfig = ''
      redir https://navidrome.zinetin.me{uri} permanent
    '';
  };
}
