{ ... }:

{
  # Also sets up MariaDB with a local "grimmory" database and user.
  services.grimmory = {
    enable = true;
    host = "127.0.0.1";
    port = 6060;
    booksDir = "/srv/media/library";
    bookdropDir = "/srv/media/bookdrop";
    database.passwordFile = "/var/lib/secrets/grimmory-db";
  };

  # Grimmory's database remembers books under /books, the path in the container.
  systemd.services.grimmory.serviceConfig.BindPaths = [
    "/srv/media/library:/books"
  ];

  services.caddy.virtualHosts = {
    "http://grimmory.zinetin.me".extraConfig = ''
      reverse_proxy 127.0.0.1:6060
    '';
    "http://books.zinetin.me".extraConfig = ''
      redir https://grimmory.zinetin.me{uri} permanent
    '';

  };

  systemd.tmpfiles.rules = [
    "d /srv/media/library  0755 grimmory grimmory -"
    "d /srv/media/bookdrop 0755 grimmory grimmory -"
  ];
}
