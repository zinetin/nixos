{ lib, pkgs, ... }:

let
  dir = "/var/lib/patzer";
  nitro = "100.101.222.90";   # z-nitro's Tailscale IP
in
{
  virtualisation.oci-containers.containers.patzer = {
    image = "ghcr.io/sikamikanikobg/patzer:latest";
    volumes = [ "${dir}:/app/data" ];
    environment = {
      HOST = "127.0.0.1";
      PORT = "8800";
      COOKIE_SECURE = "true";   # it's only reached over HTTPS (Tailscale or Cloudflare)
    };
    # Host networking, so Patzer can reach the Ollama relay on 127.0.0.1
    extraOptions = [ "--network=host" "--memory=1g" ];
  };

  virtualisation.oci-containers.containers.patzer = {
    image = "ghcr.io/sikamikanikobg/patzer:latest";
    user = "7001:7001";   # its own ID, so its files don't belong to anyone else
    volumes = [ "${dir}:/app/data" ];
    # ... environment and extraOptions as before
  };

  systemd.tmpfiles.rules = [ "d ${dir} 0750 7001 7001 -" ];  # Patzer only accepts local Ollama addresses, so relay

  # 127.0.0.1:11434 to Ollama on the Nitro over Tailscale
  systemd.services.ollama-relay = {
    description = "Relay local Ollama requests to z-nitro";
    wantedBy = [ "multi-user.target" ];
    after = [ "tailscaled.service" ];
    serviceConfig = {
      ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:11434,bind=127.0.0.1,fork,reuseaddr TCP:${nitro}:11434";
      DynamicUser = true;
      Restart = "always";
      RestartSec = 5;
    };
  };

  # Private HTTPS address: https://<IONOS's full Tailscale name>:8446
  systemd.services.tailscale-apps.script = lib.mkAfter ''
    tailscale serve --bg --https=8446 http://127.0.0.1:8800
  '';
}
