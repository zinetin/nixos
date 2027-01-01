{ pkgs, ... }:

let
  common = {
    repository = "rest:http://100.74.154.83:8000/z-optiplex/";   # z-ionos
    passwordFile = "/var/lib/secrets/restic-password";
    environmentFile = "/var/lib/secrets/restic-rest.env";
    initialize = true;
  };
  # Add radarr, sonarr and lidarr here once they're installed
  services = "navidrome jellyfin audiobookshelf";
in
{
  # Receives z-ionos's backups, on the 1TB drive
  services.restic.server = {
    enable = true;
    dataDir = "/srv/storage/restic";
    listenAddress = "8000";
    appendOnly = true;
    privateRepos = true;
  };
  systemd.services.restic-rest-server.unitConfig.RequiresMountsFor = "/srv/storage";
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8000 ];

    # z-hp255 may copy this folder, read-only, and do nothing else
  users.users.root.openssh.authorizedKeys.keys = [
    ''command="${pkgs.rrsync}/bin/rrsync -ro /var/lib/restic/",restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJiPeEOiQ8U9ZW1k0HpfOUn+8pFaJfs0ojie1IruL5Ei root@z-hp255 backup-pull''
  ];

  services.restic.backups.apps = common // {
    paths = [
      "/var/lib/secrets"
      "/var/lib/navidrome"
      "/var/lib/jellyfin"
      "/var/lib/audiobookshelf"
      "/home/szintrin/libation"     # Libation's database and Audible logins
      # "/var/lib/radarr"
      # "/var/lib/sonarr"
    ];
    exclude = [
      "/var/lib/jellyfin/metadata"           # posters etc.: Jellyfin fetches them again
      "/var/lib/audiobookshelf/metadata/cache"
      "*/MediaCover"                         # Radarr/Sonarr artwork
    ];
    backupPrepareCommand = "systemctl stop ${services} || true";
    backupCleanupCommand = "systemctl start ${services} || true";
    timerConfig = { OnCalendar = "*-*-* 05:00"; RandomizedDelaySec = "15m"; Persistent = true; };
  };
}
