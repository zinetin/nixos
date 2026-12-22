{ pkgs, ... }:

{
  users.groups.ncsftp = { };
  users.users.ncsftp = {
    isSystemUser = true;
    group = "ncsftp";
    home = "/srv/storage/nextcloud";
    shell = "${pkgs.shadow}/bin/nologin";
    openssh.authorizedKeys.keys = [
      # the key Nextcloud generates
    ];
  };

  services.openssh.extraConfig = ''
    Match User ncsftp
      ForceCommand internal-sftp
      AllowTcpForwarding no
      X11Forwarding no
  '';

  systemd.tmpfiles.rules = [
    "d /srv/storage/nextcloud 0750 ncsftp ncsftp -"
  ];
}
