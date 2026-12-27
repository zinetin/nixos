{ pkgs, ... }:

{
  users.groups.ncsftp = { };
  users.users.ncsftp = {
    isSystemUser = true;
    group = "ncsftp";
    extraGroups = [ "users" ];
    home = "/srv/storage/nextcloud";
    shell = "${pkgs.shadow}/bin/nologin";
    openssh.authorizedKeys.keys = [
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAAAgQDjIU9vX7Y8cH7/rZYStfRKhqVk1sdysikKylGwFHZ0SXgjFGf3itsMNJ/ppOeecerDesHCmoIp87sqQ7xPvUzqOC71WP8xLwV04teAvNnYBWMEjPtGzD8j7FvS4vBySjRlrkCAYOnYcmR6EzR4cbJol61ybo9qmkezFXwpI9WDSw== z-ionos"
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAAAgQC8wXENypa5pt+oLvHedm7zPsOMOHu/6L0qUQuNlAuVnIV063jJt9OOvFTITsY6AQ1o756qC2bKm2idDIapQPODof8oY0tJeuuziYxG/GPkCYuuZlYpgpFylEQkxczRjgL7IUPg5g5BqK7P7ckIQG8ke93R7pTxp7yVtTu4JjIUFw== z-ionos"
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAAAgQCjNJHomZurYvx75sWmy+wjJkui5aNlqHT7fmevhR8OTJxVtjXDv3Cpm/wpMDJlg8DK9nUkh/dy2sb2uuir+cYDc23/dupShdrPwx7oYb39snum6AffD4tt9T5pcQPQRSG0s/Lw7Ss9+20uO/edJWqkoYdhH/rz8roPh9AHb0tNiQ== z-ionos"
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
