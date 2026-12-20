{ ... }:

{
  imports = [
    ./caddy.nix
    ./cloudflared.nix
    ./grimmory.nix
    ./jellyfin.nix
    ./kavita.nix
    ./mealie.nix
    ./navidrome.nix
    ./nextcloud.nix
    ./odysseus.nix
    ./silverbullet.nix
    ./tailscale.nix
  ];

  # Music and books live outside the apps' own state folders.
  systemd.tmpfiles.rules = [
    "d /srv/media          0755 root      root      -"
    "d /srv/media/music    0755 nextcloud nextcloud -"
    "d /srv/media/videos   0755 nextcloud nextcloud -"
    "d /srv/media/library  0755 grimmory  grimmory  -"
    "d /srv/media/bookdrop 0755 grimmory  grimmory  -"
    "d /var/lib/secrets    0700 root      root      -"
  ];
}
