{ ... }:

{
  imports = [
    ./caddy.nix
    ./cloudflared.nix
    ./grimmory.nix
    ./kavita.nix
    ./mealie.nix
    ./navidrome.nix
    ./silverbullet.nix
  ];

  # Music and books live outside the apps' own state folders.
  systemd.tmpfiles.rules = [
    "d /srv/media          0755 root     root     -"
    "d /srv/media/music    0755 root     root     -"
    "d /srv/media/library  0755 grimmory grimmory -"
    "d /srv/media/bookdrop 0755 grimmory grimmory -"
    "d /var/lib/secrets    0700 root     root     -"
  ];
}
