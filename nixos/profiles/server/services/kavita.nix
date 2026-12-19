{ ... }:

{
  services.kavita = {
    enable = true;
    settings = {
      IpAddresses = "127.0.0.1";
      Port = 5000;
    };
    credentials.token_key = "/var/lib/secrets/kavita-token";
  };

  # Kavita's database remembers books under /library, the path in the container.
  systemd.services.kavita.serviceConfig.BindPaths = [
    "/srv/media/library:/library"
  ];
  services.caddy.virtualHosts = {
    "http://kavita.zinetin.me".extraConfig = ''
      reverse_proxy 127.0.0.1:5000
    '';
  };
}
