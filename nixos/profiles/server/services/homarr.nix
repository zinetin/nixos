{ lib, ... }:

{
  virtualisation.oci-containers.containers.homarr = {
    image = "ghcr.io/homarr-labs/homarr:latest";
    ports = [ "127.0.0.1:7575:7575" ];
    volumes = [ "/var/lib/homarr:/appdata" ];
    environmentFiles = [ "/var/lib/secrets/homarr.env" ];
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 80 ];

  systemd.services.caddy = {
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
  };

  systemd.tmpfiles.rules = [ "d /var/lib/homarr 0750 root root -" ];

  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=8447 http://127.0.0.1:7575
  '';
}
