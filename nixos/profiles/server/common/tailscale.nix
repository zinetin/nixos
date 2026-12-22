{ config, pkgs, ... }:

{
  services.tailscale = {
    enable = true;
    openFirewall = true; # allows faster direct connections
  };

  # Private HTTPS addresses, only reachable from your own Tailscale devices:
  #   https://<full name>        Nextcloud
  #   https://<full name>:8443   Navidrome
  #   https://<full name>:8444   Jellyfin
  #
  # Needs MagicDNS and HTTPS Certificates turned on in the Tailscale admin page.
  # After the first "tailscale up", run: systemctl restart tailscale-apps
  systemd.services.tailscale-apps = {
    description = "Share apps over Tailscale";
    wantedBy = [ "multi-user.target" ];
    wants = [ "tailscaled.service" ];
    after = [ "tailscaled.service" ];

    path = [
      config.services.tailscale.package
      pkgs.jq
    ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = 90;
    };

    script = ''
      state=
      for _ in $(seq 20); do
        state=$(tailscale status --json --peers=false | jq -r .BackendState) || true
        [ "$state" = Running ] && break
        [ "$state" = NeedsLogin ] && break
        sleep 1
      done

      if [ "$state" != Running ]; then
        echo "Tailscale isn't logged in yet (state: $state), skipping"
        exit 0
      fi

      tailscale serve reset
      tailscale serve --bg --https=443  http://127.0.0.1:8081
      tailscale serve --bg --https=8443 http://127.0.0.1:4533
      tailscale serve --bg --https=8444 http://127.0.0.1:8096
    '';
  };
}
