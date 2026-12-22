{ config, pkgs, ... }:

{
  services.tailscale = {
    enable = true;
    openFirewall = true; # allows faster direct connections
  };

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
    '';
  };
}
