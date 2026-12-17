{ lib, pkgs, ... }:

{
  # The NixOS cloudflared module needs a credentials file. This tunnel is
  # managed from the dashboard with a token, so it gets its own small service.
  systemd.services.cloudflared = {
    description = "Cloudflare Tunnel";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" "caddy.service" ];

    serviceConfig = {
      # Contains: TUNNEL_TOKEN=...
      EnvironmentFile = "/var/lib/secrets/cloudflared.env";
      ExecStart = "${lib.getExe pkgs.cloudflared} tunnel --no-autoupdate run";
      DynamicUser = true;
      Restart = "always";
      RestartSec = 5;
    };
  };
}
