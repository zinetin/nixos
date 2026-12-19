{ ... }:

{
  # Videos are read from /srv/media/videos, the folder Nextcloud uploads to.
  services.jellyfin.enable = true;

  # Tailscale only: Cloudflare restricts video on its free plan.
  # This allows plain http://z-ionos:8096, for TVs and apps that don't like HTTPS.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8096 ];
}  
