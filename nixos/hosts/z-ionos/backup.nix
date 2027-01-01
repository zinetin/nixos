{ pkgs, ... }:

let
  common = {
    repository = "rest:http://100.83.76.21:8000/z-ionos/";   # z-optiplex
    passwordFile = "/var/lib/secrets/restic-password";
    environmentFile = "/var/lib/secrets/restic-rest.env";
    initialize = true;
  };
  services = "mealie kavita silverbullet docker-odysseus docker-patzer docker-homarr docker-tsidp";
in
{
  # Receives z-optiplex's backups
  services.restic.server = {
    enable = true;
    dataDir = "/var/lib/restic";
    listenAddress = "8000";
    appendOnly = true;
    privateRepos = true;      # each client can only reach its own repository
  };
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8000 ];

  # Consistent database dumps, just before the backups run
  services.postgresqlBackup = {
    enable = true;
    databases = [ "nextcloud" ];
    startAt = "*-*-* 03:30";
  };
  services.mysqlBackup = {
    enable = true;
    databases = [ "grimmory" ];
    calendar = "*-*-* 03:30";
  };

  # z-hp255 may copy this folder, read-only, and do nothing else
  users.users.root.openssh.authorizedKeys.keys = [
    ''command="${pkgs.rrsync}/bin/rrsync -ro /var/lib/restic/",restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJiPeEOiQ8U9ZW1k0HpfOUn+8pFaJfs0ojie1IruL5Ei root@z-hp255 backup-pull''
  ];

  # Small app data. The apps are paused for the minute or so this takes,
  # so their SQLite databases are copied cleanly.
  services.restic.backups.apps = common // {
    paths = [
      "/var/lib/secrets"
      "/var/lib/private/mealie"
      "/var/lib/kavita"
      "/var/lib/silverbullet"
      "/var/lib/grimmory"
      "/var/lib/odysseus"
      "/var/lib/patzer"
      "/var/lib/homarr"
      "/var/lib/tsidp"
      "/var/backup"             # the database dumps above
    ];
    exclude = [ "/var/lib/odysseus/data/huggingface" ];
    backupPrepareCommand = "systemctl stop ${services} || true";
    backupCleanupCommand = "systemctl start ${services} || true";
    timerConfig = { OnCalendar = "*-*-* 04:00"; RandomizedDelaySec = "15m"; Persistent = true; };
  };

  # Nextcloud files and your books. Nothing needs pausing.
  services.restic.backups.files = common // {
    paths = [
      "/var/lib/nextcloud/config"
      "/var/lib/nextcloud/data"
      "/srv/media/library"
    ];
    exclude = [ "/var/lib/nextcloud/data/appdata_*/preview" ];
    timerConfig = { OnCalendar = "*-*-* 04:30"; RandomizedDelaySec = "15m"; Persistent = true; };
  };
}
