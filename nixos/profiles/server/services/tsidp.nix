{ ... }:

{
  # Tailscale's OIDC login server. Joins the tailnet as its own device:
  # https://idp.taila51bb9.ts.net
  virtualisation.oci-containers.containers.tsidp = {
    image = "ghcr.io/tailscale/tsidp:latest";
    volumes = [ "/var/lib/tsidp:/data" ];
    environmentFiles = [ "/var/lib/secrets/tsidp.env" ];
    environment = {
      TAILSCALE_USE_WIP_CODE = "1";
      TS_STATE_DIR = "/data";
      TS_HOSTNAME = "idp";
      TS_ADVERTISE_TAGS = "tag:tsidp";
    };
  };

  systemd.tmpfiles.rules = [ "d /var/lib/tsidp 0700 root root -" ];
}
