{ ... }:

{
  services.navidrome = {
    enable = true;
    settings = {
      Address = "127.0.0.1";
      Port = 4533;
      MusicFolder = "/srv/media/music/Current";
    };
  };

  services.caddy.virtualHosts = {
    "http://music.zinetin.me".extraConfig = ''
      redir https://navidrome.zinetin.me{uri} permanent
    '';
    "http://navidrome.zinetin.me".extraConfig = ''
      reverse_proxy 127.0.0.1:4533
    '';
  };
}
