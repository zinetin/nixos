{ lib, pkgs, ... }:

let
  dir = "/var/lib/odysseus";
  network = "odysseus";
in
{
  # Odysseus isn't in nixpkgs, so it runs as containers, with the same helper
  # images and versions as the official compose file. Nothing is published to
  # the internet: you reach it over Tailscale at https://<full name>:8445
  virtualisation.oci-containers = {
    backend = "docker";

    containers = {
      odysseus = {
        # "latest" is only downloaded once. See below for how to update.
        image = "ghcr.io/odysseus-dev/odysseus:latest";
        networks = [ network ];
        ports = [ "127.0.0.1:7000:7000" ];
        dependsOn = [
          "odysseus-chromadb"
          "odysseus-searxng"
        ];
        volumes = [
          "${dir}/data:/app/data"
          "${dir}/logs:/app/logs"
          "${dir}/data/ssh:/app/.ssh"
          "${dir}/data/huggingface:/app/.cache/huggingface"
          "${dir}/data/local:/app/.local"
        ];
        environment = {
          SEARXNG_INSTANCE = "http://odysseus-searxng:8080";
          CHROMADB_HOST = "odysseus-chromadb";
          CHROMADB_PORT = "8000";
          DATABASE_URL = "sqlite:///./data/app.db";

          AUTH_ENABLED = "true";
          LOCALHOST_BYPASS = "false";
          ODYSSEUS_ADMIN_USER = "zinetin";

          # Its own user ID, so its files don't belong to your account.
          PUID = "7000";
          PGID = "7000";
        };
        # Stops it from starving your other apps of memory.
        extraOptions = [ "--memory=2g" ];
      };

      odysseus-chromadb = {
        image = "docker.io/chromadb/chroma:1.5.9@sha256:1e0b73a187a28757c572acba508c46f48c9e8b0acaf5c20e6d95cdedce1acdf6";
        networks = [ network ];
        volumes = [ "${dir}/chromadb:/data" ];
        environment.ANONYMIZED_TELEMETRY = "FALSE";
      };

      odysseus-searxng = {
        image = "docker.io/searxng/searxng:2026.10.24-ef0ec03da@sha256:7c7cbe509429e82755104b2a95f52085a98633c95d53f44e4e905fa3a59f08c8";
        networks = [ network ];
        volumes = [ "${dir}/searxng:/etc/searxng" ];
        capabilities = {
          ALL = false;
          CHOWN = true;
          SETGID = true;
          SETUID = true;
          DAC_OVERRIDE = true;
        };
      };
    };
  };

  systemd.services = {
    # Makes the folders, the private network and SearXNG's settings.
    odysseus-setup = {
      description = "Prepare Odysseus";
      requires = [ "docker.service" ];
      after = [ "docker.service" ];
      path = [
        pkgs.docker
        pkgs.openssl
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        mkdir -p ${dir}/data/ssh ${dir}/data/huggingface ${dir}/data/local
        mkdir -p ${dir}/logs ${dir}/chromadb ${dir}/searxng
        chmod 711 ${dir}

        docker network inspect ${network} >/dev/null 2>&1 \
          || docker network create ${network}

        if [ ! -s ${dir}/searxng/settings.yml ]; then
          {
            echo "use_default_settings: true"
            echo "server:"
            echo "  secret_key: \"$(openssl rand -hex 32)\""
            echo "search:"
            echo "  formats:"
            echo "    - html"
            echo "    - json"
          } > ${dir}/searxng/settings.yml
        fi
      '';
    };

    docker-odysseus = {
      requires = [ "odysseus-setup.service" ];
      after = [ "odysseus-setup.service" ];
    };
    docker-odysseus-chromadb = {
      requires = [ "odysseus-setup.service" ];
      after = [ "odysseus-setup.service" ];
    };
    docker-odysseus-searxng = {
      requires = [ "odysseus-setup.service" ];
      after = [ "odysseus-setup.service" ];
    };

    # Adds Odysseus to the private addresses set up in tailscale.nix.
    tailscale-apps.script = lib.mkAfter ''
      tailscale serve --bg --https=8445 http://127.0.0.1:7000
    '';
  };

  # To update Odysseus:
  #   sudo docker pull ghcr.io/odysseus-dev/odysseus:latest
  #   sudo systemctl restart docker-odysseus
}
